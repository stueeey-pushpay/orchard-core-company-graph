---
description: The runtime sequence that takes an event through WorkflowManager — starting new instances on matching start activities, resuming halted instances on matching blocking activities, traversing the activity graph by outcomes, persisting state when blocked
tags: [flow, orchardcore, workflows, activities, events, persistence]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Workflow Execution Flow

How an event fired into [`IWorkflowManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowManager.cs#L8-L69)`.`[`TriggerEventAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowManager.cs#L39) translates into two distinct paths — starting new workflow instances whose start activity matches the event, and resuming existing halted instances whose blocking activity matches — both ending in graph traversal through activity outcomes, and state persistence at halt or completion.

## Why This Matters

Workflows are Orchard's automation primitive: event-driven, graph-shaped, persistent across requests. Every non-trivial interaction hangs on three mechanical details — how an event dispatches to zero or many workflows, how the graph is walked via outcomes-to-transitions, and how state is serialised so execution can survive a process restart or span multiple requests. Mis-modelling any of these produces stuck workflows or duplicate execution.

| Without this model | With this model |
|--------------------|-----------------|
| Automation would be request-scoped | Workflow state survives restarts; resumes on the event that arrives minutes or weeks later |
| Every workflow type would need custom trigger glue | `TriggerEventAsync` fans out to every interested type/instance via reflection-discovered `ActivityRecord`s |
| Long-running automations would block the request | Event activities halt immediately; work resumes asynchronously when the next event arrives |
| Concurrent events could double-execute a workflow | Distributed locks per instance (atomic) and per type (singleton/exclusive) serialise execution |

## Scope

This flow covers `IWorkflowManager.TriggerEventAsync` dispatching via [`StartWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L344-L391) (new instance) or [`ResumeWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L243-L292) (halted instance), then [`ExecuteWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L393-L529) walking the activity graph. User-task activities, HTTP workflow routes, and timer-driven workflows are all specialisations that funnel into the same mechanism — called out where they matter. [`RestartWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L294-L342) is a close sibling to `StartWorkflowAsync` differing mainly in lifecycle hooks (`OnWorkflowRestartingAsync`/`OnWorkflowRestartedAsync`) and hook order — not covered here.

## Trigger

Any component that holds `IWorkflowManager` and calls `TriggerEventAsync(name, input, correlationId, isExclusive, isAlwaysCorrelated)`. Real callers in source:

- **Content events** — [`OrchardCore.Contents.Workflows.Handlers.ContentsHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Workflows/Handlers/ContentsHandler.cs#L10-L72)` : `[`ContentHandlerBase`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/ContentHandlerBase.cs#L3-L91) translates [`IContentHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/IContentHandler.cs#L3-L62) events into workflow event triggers. Event names are `nameof(<ActivityClass>)`: `ContentCreatedEvent`, `ContentUpdatedEvent`, `ContentDraftSavedEvent`, `ContentPublishedEvent`, `ContentUnpublishedEvent`, `ContentDeletedEvent`, `ContentVersionedEvent`.
- **HTTP routes** — [`WorkflowActionFilter`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Http/Filters/WorkflowActionFilter.cs#L11-L190)` : IAsyncActionFilter` matches routes against indexed workflow route entries and triggers; [`HttpWorkflowController`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Http/Controllers/HttpWorkflowController.cs#L14-L283)`.`[`Invoke`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Http/Controllers/HttpWorkflowController.cs#L73-L213)` / `[`Trigger`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Http/Controllers/HttpWorkflowController.cs#L215-L264) are the direct HTTP entry points
- **Timer** — [`TimerBackgroundTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Timers/TimerBackgroundTask.cs#L7-L18)` : `[`IBackgroundTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/BackgroundTasks/IBackgroundTask.cs#L3-L6) periodically triggers [`TimerEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Timers/TimerEvent.cs#L12-L106)-based workflows
- **User task** — [`UserTaskEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/UserTasks/Activities/UserTaskEvent.cs#L9-L55) activities are resumed by admin UI actions
- **Signals** — modules can raise named signals via [`ISignal`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Caching/ISignal.cs#L7-L11) that [`SignalEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Http/Activities/SignalEvent.cs#L10-L47) activities react to
- **Scripts / recipes** — recipe steps and scripting helpers can trigger arbitrary events by name

## Stages

### 1. Event dispatch — fan out to interested workflows

**Actor**: [`WorkflowManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L15-L601)`.`[`TriggerEventAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L135-L241)`(name, input, correlationId, isExclusive, isAlwaysCorrelated)`
**Action**:
- Looks up the activity type via `_activityLibrary.`[`GetActivityByName`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IActivityLibrary.cs#L24)`(name)`. If absent, logs **Error** `"Activity '{ActivityName}' was not found"` and returns an empty collection — events for unknown activities are silently ignored by callers. (Not to be confused with the separate `LogWarning` `"Requested activity '{ActivityName}' does not exist in the library..."` emitted elsewhere during activity instantiation.)
- Queries `_workflowStore.ListByActivityNameAsync(name, correlationId, isAlwaysCorrelated)` — every **halted instance** whose `BlockingActivities` includes an entry with this name, filtered by correlation.
- Queries `_workflowTypeStore.GetByStartActivityAsync(name)` — every **workflow type definition** whose start activity matches this name.
- For each candidate (both resume and start paths), applies a chain of gates before execution:
  - **Scope recursion guard**: `_recursions` dict keyed by `workflow.WorkflowId` (resume path) or `workflowType.WorkflowTypeId` (start path). Non-zero count → skip (prevents same-scope reentrance). Emits Debug log `"Don't allow scope recursion per workflow instance id: '{Workflow}'."` (resume) or `"Don't allow scope recursion per workflow type: '{WorkflowType}'."` (start; the placeholder resolves to `workflowType.Name`, not the TypeId).
  - **Distributed lock**: atomic workflow instances → `_distributedLock.TryAcquireWorkflowLockAsync(workflow)`; singletons / exclusive events → `_distributedLock.TryAcquireWorkflowTypeLockAsync(workflowType, isExclusive)`. Lock unavailable → skip. (See [`IDistributedLock`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Locking/Distributed/IDistributedLock.cs#L3).)
  - **Max recursion depth**: `_currentRecursionDepth > MaxRecursionDepth` → log `"The max recursion depth of 'Workflow' executions has been reached."` and break.
  - **Atomic freshness re-check**: atomic workflows reload from store post-lock to confirm still existing and still correlated.
  - **Singleton + exclusive checks** (start path only): `workflowType.IsSingleton && HasHaltedInstanceAsync` → skip; `isExclusive` with existing correlated start-halted → skip.

**Output**: A list of `(`[`Workflow`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/Workflow.cs#L8-L54)`, blockingActivity)` tuples to resume and a list of `(workflowType, startActivity)` tuples to start.
**Failure**: Each candidate either proceeds or is silently skipped. The only propagating failure is a logger-reported recursion/library miss; callers see an empty or partial result.

### 2. Start path — new workflow instance

**Actor**: [`WorkflowManager.StartWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L344-L391)`(workflowType, startActivity, input, correlationId)`
**Action**:
- `NewWorkflow(workflowType, correlationId)` — creates a `Workflow` instance with fresh `WorkflowId`, empty `State`, and the correlation id.
- `CreateWorkflowExecutionContextAsync(workflowType, workflow, input)` — builds the [`WorkflowExecutionContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowExecutionContext.cs#L3-L146) (input/output/properties/activities map/cancellation token).
- Sets `Status = `[`WorkflowStatus`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowStatus.cs#L5-L15)`.Starting`.
- Fires activity lifecycle hooks in order: [`OnInputReceivedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L57-L60)`(input)` on every activity, then [`OnWorkflowStartingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L62-L65).
- If `workflowContext.CancellationToken.IsCancellationRequested` after Starting: return without executing.
- `startActivity.`[`CanExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L27-L30)`(workflowContext, activityContext)` gate — false → `Status = Idle`, return.
- [`OnWorkflowStartedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L67-L70) fires on every activity.
- `ExecuteWorkflowAsync(workflowContext, startActivity)` — stage 4.
- Post-execution: if `Status == Finished && workflowType.DeleteFinishedWorkflows`, skip persist; otherwise `PersistAsync`.

**Output**: A populated `WorkflowExecutionContext` with final `Status` (Finished, Halted, Faulted, or Idle).

### 3. Resume path — existing halted instance

**Actor**: [`WorkflowManager.ResumeWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L243-L292)`(workflow, awaitingActivity, input)`
**Action**:
- `_workflowTypeStore.GetAsync(workflow.WorkflowTypeId)` to load the type definition (graph).
- Locates the [`ActivityRecord`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/ActivityRecord.cs#L5-L28) matching `awaitingActivity.ActivityId`.
- `CreateWorkflowExecutionContextAsync(workflowType, workflow, input)` — rehydrates the execution context from persisted `Workflow.State`.
- Sets `Status = WorkflowStatus.Resuming`.
- Fires `OnInputReceivedAsync(input)` then [`OnWorkflowResumingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L82-L85) on every activity.
- Cancellation check as in stage 2.
- `CanExecuteAsync` gate on the awaiting activity — false → `Status = Halted`, return (blocking activity stays).
- [`OnWorkflowResumedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L87-L90) fires on every activity.
- **Removes `awaitingActivity` from `workflow.BlockingActivities`** — the instance is no longer blocking on this particular wait.
- `ExecuteWorkflowAsync(workflowContext, activityRecord)` — stage 4.
- Post-execution: if `Status == Finished && workflowType.DeleteFinishedWorkflows`, calls `_workflowStore.DeleteAsync(workflow)`; otherwise `PersistAsync`.

**Output**: Same shape as stage 2.

### 4. Graph traversal — `ExecuteWorkflowAsync`

**Actor**: [`WorkflowManager.ExecuteWorkflowAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L393-L529)`(workflowContext, activity)`
**Action**: A stack-based walk through the graph:
- [`IncrementRecursion`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L531-L536)`(workflow)` increments counters at three keys: `_recursions[workflow.WorkflowId]`, `_recursions[workflow.WorkflowTypeId]`, and `_currentRecursionDepth`. The type-keyed counter is what blocks start-path candidates during a resume's nested `TriggerEventAsync` calls.
- Initialises `scheduled = new Stack<ActivityRecord>()`, pushes the entry activity.
- `isResuming = (Status == Resuming)`, `isFirstPass = true`.
- `Status = Executing`.
- **Loop while scheduled is non-empty**:
  - Pop activity.
  - [`OnActivityExecutingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L92-L95) broadcast.
  - Cancellation token check — break if requested.
  - Invoke the activity:
    - If resuming: `activity.`[`ResumeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L47-L50)`(workflowContext, activityContext)` (consumes the `isResuming` flag so subsequent activities fall into normal execution).
    - Else: `activity.`[`ExecuteAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L37-L40)`(workflowContext, activityContext)`.
  - Inspect [`ActivityExecutionResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/ActivityExecutionResult.cs#L3-L22):
    - `IsHalted == true` and `isFirstPass == true`: **re-invoke `ResumeAsync` immediately** (the "first-pass re-entrance" — lets an event activity's Resume consume input that arrived alongside the start). If still halted after that, add to `blocking` list.
    - `IsHalted == true` and not first-pass: add to `blocking` list, continue to next scheduled.
    - Otherwise: use `result.Outcomes`.
  - On exception: log Error `"An unhandled error occurred while executing an activity. Workflow ID: '{WorkflowTypeId}'. Activity: '{ActivityId}', '{ActivityName}'. Putting the workflow in the faulted state."`, call `workflowContext.`[`Fault`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowExecutionContext.cs#L102-L106)`(ex, activityContext)`, then [`DecrementRecursion`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L538-L543)`(workflow)` and set a local `recursionDecremented = true` sentinel before calling `_workflowFaultHandler.`[`OnWorkflowFaultAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowFaultHandler.cs#L7-L11)`(this, workflowContext, activityContext, ex)`. The sentinel tells the `finally` block to skip its own `DecrementRecursion` to avoid a double-decrement. Returns `blocking.Distinct()`.
  - [`OnActivityExecutedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L97-L100) broadcast.
  - For each outcome name in `result.Outcomes`: find the matching [`Transition`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/Transition.cs#L6-L24) by `SourceActivityId + SourceOutcomeName`; push the destination activity onto `scheduled`, **unless destination == source** (self-loops silently dropped).
  - `isFirstPass = false`.
- After loop: `blockingActivities = blocking.Distinct()`.
- Sets `Status` to `Halted` if blocking is non-empty OR existing `BlockingActivities` is non-empty, else `Finished`.
- For each newly blocking activity: if not already in `workflow.BlockingActivities`, appends [`BlockingActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/BlockingActivity.cs#L3-L18)`.`[`FromActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/BlockingActivity.cs#L5-L13)`(blockingActivity)`.
- `finally`: decrements `_recursions[workflow.WorkflowId]`.

**Output**: A distinct list of blocking activities. The `workflowContext` reflects the final state.
**Failure**: Activity exceptions set `Status = Faulted`, fire the fault handler, and return partial blocking. The workflow state at that point is persisted by the caller (stage 2 or 3) so the fault is durable.

### 5. State serialisation — `PersistAsync`

**Actor**: [`WorkflowManager.PersistAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L545-L558)`(workflowContext)`
**Action**: Builds a [`WorkflowState`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowState.cs#L8-L40) record by serialising via `_jsonSerializerOptions`:
- `state.Input = SerializeAsync(workflowContext.Input)`
- `state.Output = SerializeAsync(workflowContext.Output)`
- `state.Properties = SerializeAsync(workflowContext.Properties)`
- `state.LastResult = SerializeAsync(workflowContext.LastResult)`
- `state.ExecutedActivities = workflowContext.ExecutedActivities.ToList()`
- `state.ActivityStates = workflowContext.Activities.ToDictionary(kv => kv.Key, kv => kv.Value.Activity.Properties)` — per-activity properties dict
- Assigns `workflow.State = JObject.FromObject(state, _jsonSerializerOptions)`
- `_workflowStore.SaveAsync(workflow)` — stages the document save on the YesSql session (commits when the hosting scope disposes, per the [content save flow](content-save.md))

**Output**: The workflow document is staged for persistence with the fully-serialised execution state.
**Failure**: JSON-serialisation errors or session errors propagate — the caller returns a context whose in-memory state may not match the (un)persisted state.

### 6. The special shape of `EventActivity`

**Actor**: [`EventActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/EventActivity.cs#L5-L12)` : `[`Activity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L10-L159) (base class)
**Action**: The base [`Execute`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/EventActivity.cs#L7-L11) method returns `Halt()` unconditionally — event activities always halt waiting for their event to arrive. The interesting behaviour lives in each concrete event's `ResumeAsync`, which is what runs when the matching `TriggerEventAsync` fires. This is why stage 4's "first-pass re-entrance" matters: the first time through, the event activity halts; the immediate re-invocation of `ResumeAsync` lets it consume any input that came with the trigger, producing real outcomes instead of getting stuck forever.
**Output**: A halted execution on first pass; real outcomes on subsequent resume invocations.

## Termination

Three ways a workflow instance ends:

- **Finished** — no activities are blocking after the graph walk. If `workflowType.DeleteFinishedWorkflows`, `_workflowStore.DeleteAsync` removes the instance; otherwise `PersistAsync` records it as `Status = Finished` for audit/history.
- **Halted** — one or more event activities are blocking. `PersistAsync` records state and the `BlockingActivities` list. Instance waits for a matching `TriggerEventAsync` to hit one of its blockers.
- **Faulted** — an activity threw. `workflowContext.Fault(ex, activityContext)` records the fault; [`IWorkflowFaultHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowFaultHandler.cs#L5-L12)`.OnWorkflowFaultAsync` runs (default: logs and sets status); `PersistAsync` persists the faulted state. A corresponding [`WorkflowFaultEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Events/WorkflowFaultEvent.cs#L9-L75) activity type can start or resume *other* workflows in response to the fault, giving fault-driven compensation flows.

## Flow Diagram

```mermaid
sequenceDiagram
    participant Src as Event source<br/>(filter / controller / timer / content handler)
    participant Mgr as WorkflowManager
    participant Store as WorkflowTypeStore + WorkflowStore
    participant Lock as IDistributedLock
    participant Act as Activities<br/>(graph + ActivityContext)
    participant Fault as IWorkflowFaultHandler

    Src->>+Mgr: TriggerEventAsync(name, input, correlationId)
    Mgr->>+Store: ListByActivityNameAsync (halted)
    Store-->>-Mgr: halted instances
    Mgr->>+Store: GetByStartActivityAsync (types)
    Store-->>-Mgr: start candidates

    loop per resume candidate
        Mgr->>Lock: TryAcquireWorkflowLockAsync (atomic only)
        alt locked
            Mgr->>Mgr: ResumeWorkflowAsync — rehydrate context, remove blocker, ExecuteWorkflowAsync
        else lock denied or recursion/correlation gate
            Note over Mgr: silently skip this candidate
        end
    end

    loop per start candidate
        Mgr->>Lock: TryAcquireWorkflowTypeLockAsync (singleton / exclusive)
        alt locked
            Mgr->>Mgr: StartWorkflowAsync — new instance, context, ExecuteWorkflowAsync
        else lock denied or singleton/exclusive gate
            Note over Mgr: silently skip this candidate
        end
    end

    Note over Mgr,Act: ExecuteWorkflowAsync — stack-based graph walk

    loop per popped activity
        Mgr->>+Act: ExecuteAsync (or ResumeAsync if resuming)
        alt normal outcome
            Act-->>-Mgr: ActivityExecutionResult (outcomes, IsHalted=false)
            Mgr->>Mgr: push destination activity per transition
        else halted (event activity)
            Act-->>Mgr: ActivityExecutionResult.Halted
            alt first pass
                Mgr->>+Act: ResumeAsync (immediate re-entrance)
                Act-->>-Mgr: result
            else later pass
                Mgr->>Mgr: add to blocking list
            end
        else exception
            Act-->>Mgr: throw
            Mgr->>+Fault: OnWorkflowFaultAsync
            Fault-->>-Mgr: Status = Faulted
        end
    end

    Mgr->>Mgr: Status = Finished if no blocking, else Halted
    opt finished AND DeleteFinishedWorkflows
        Mgr->>Store: DeleteAsync
    end
    opt not deleted
        Mgr->>+Store: PersistAsync — serialize State (Input/Output/Properties/LastResult/ExecutedActivities/ActivityStates) and SaveAsync
        Store-->>-Mgr: staged (commits at scope dispose)
    end
    Mgr-->>-Src: triggered workflows

    %% MEANING: One event fans out to N resumes + M starts; the activity graph is walked by outcomes; blocking activities halt the walk and persist state
    %% GOTCHA: EventActivity.Execute always returns Halt(). The first-pass re-entrance re-invokes ResumeAsync so triggered events with input can complete in one call
    %% GOTCHA: Transitions to an activity from itself are silently dropped — no self-loops
    %% GOTCHA: Persistence uses the current request's YesSql session — it commits at scope dispose, NOT when TriggerEventAsync returns
```

## Error Handling

| Error | Behaviour |
|-------|-----------|
| Event name has no matching activity in `_activityLibrary` | Logged at **Error**: `"Activity '{ActivityName}' was not found"`; returns empty list |
| Distributed lock not acquirable | Candidate silently skipped; no fault; next trigger retries |
| Scope recursion (nested `TriggerEventAsync` for the same instance/type) | Candidate skipped to prevent runaway recursion; logged at Debug |
| Max recursion depth exceeded | Logged as Error; loop breaks; remaining candidates not processed |
| Singleton / exclusive precondition fails | Candidate skipped silently |
| Activity throws during execute | `workflowContext.`[`Fault`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowExecutionContext.cs#L102-L106)`(ex, activityContext)`; error logged with activity id/name; [`IWorkflowFaultHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowFaultHandler.cs#L5-L12)`.`[`OnWorkflowFaultAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowFaultHandler.cs#L7-L11) invoked; blocking list returned partial |
| Workflow state serialization error | Propagates from `PersistAsync`; workflow state may diverge from in-memory |
| YesSql commit failure at scope dispose | Rolls back per [content save flow](content-save.md) stage 7 — workflow state not persisted; retry on next trigger |

## Verification

| Environment | How |
|-------------|-----|
| Source | [`WorkflowManager.TriggerEventAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Services/WorkflowManager.cs#L135-L241) end-to-end, then `StartWorkflowAsync` / `ResumeWorkflowAsync` / `ExecuteWorkflowAsync`, then `PersistAsync`. The two-path fan-out (resume halted + start new) is explicit. `EventActivity.Execute` returning `Halt()` is the single-line proof of the halt-on-entry pattern. |
| Running tenant | Enable `OrchardCore.Workflows`. Design a workflow with a `SignalEvent` start and a `ScriptTask` writing to the log. Fire the signal — observe the start, the activity execute, and the Finished status in the admin `Workflows` panel. Change the script task to halt (not a real pattern, but helpful for teaching: insert a `Wait` or a second signal event), fire again, observe the row is `Halted` with a populated `BlockingActivities`. Fire the matching event again to resume. |
| Debugging stuck workflow | Query `Workflow` documents for `Status = Halted`. Inspect `BlockingActivities` — the `Name` tells you which event it's waiting for and `CorrelationId` tells you the correlation filter. If you trigger the event and nothing resumes, check: correlation id mismatch? Activity not in `_activityLibrary` on this tenant (module disabled)? Lock held by another tenant instance? |
| Debugging duplicate execution | Check `workflowType.IsSingleton` / `isExclusive`. If neither is set, every matching event triggers all interested instances — that may be intended. Recursion-depth logs catch runaway trigger-inside-execute patterns. |
| Fault investigation | `Status = Faulted` workflows retain their execution context. `WorkflowFaultEvent` activities can be wired to trigger compensating workflows. [`DefaultWorkflowFaultHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Workflows/Handlers/DefaultWorkflowFaultHandler.cs#L7-L36) is the default — replace via DI for custom fault policies (retry, alert, quarantine). |

## Related

- [Workflow](../concepts/Workflow.md) — the capsule defining the invariant and primitives
- [Content Save Flow](content-save.md) — where workflow content events originate; where `PersistAsync`'s session commit ultimately lands
- [Shell Activation](shell-activation.md) — workflows run inside a shell scope, so their persistence semantics inherit from the scope lifecycle

*Workflows are event-driven stack machines. The graph is the program, the activity is the instruction, the outcome is the jump table, the blocking-activity list is the pending interrupt vector, and persistence is the resume point. Every stuck workflow is one of: missing event, wrong correlation, lock held elsewhere, or a fault.*
