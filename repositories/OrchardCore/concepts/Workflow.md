---
description: A graph of activities that runs in response to events, persisting state and blocking on further events
tags: [concept, orchardcore, workflow, activity, automation]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Workflow

### Capsule: Workflow

**Invariant**
A workflow is a graph of connected activities that executes in response to events, persists state between steps, and can block waiting for further events.

**Example**
A `ContentPublished` event-activity triggers on publish of a `BlogPost`. The flow moves through a `SendEmail` task-activity, then a `Wait` event-activity that blocks until a `CommentCreated` event arrives with a matching correlation id. When it arrives, execution resumes from the blocking point using the persisted `State`.
//BOUNDARY: Workflows persist their state between transitions. An in-progress workflow surviving a restart is the rule, not the exception.

**Depth**
- [`Activity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/Activity.cs#L10) (base) — `GetPossibleOutcomesAsync`, `CanExecuteAsync`, `ExecuteAsync`
- Two activity shapes:
  - [`EventActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/EventActivity.cs#L5) : `Activity` / [`IEvent`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/IEvent.cs#L3) — workflow entry points, triggered by named events
  - [`TaskActivity`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/TaskActivity.cs#L5) : `Activity` / [`ITask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/ITask.cs#L3) — work steps that produce an outcome which selects the next transition
- [`Workflow`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/Workflow.cs#L8) (instance): `WorkflowId`, `WorkflowTypeId`, `CorrelationId`, `State: JsonObject`, `Status`, `BlockingActivities`, `IsAtomic`
- [`WorkflowExecutionContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Models/WorkflowExecutionContext.cs#L3) — the live execution; [`ActivityExecutionResult`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Activities/ActivityExecutionResult.cs#L3) names the outcome driving the next transition
- [`IWorkflowManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Workflows.Abstractions/Services/IWorkflowManager.cs#L8)`.TriggerEventAsync(...)` starts new workflow instances on matching start-event activities, and resumes existing workflow instances halted on a matching event, filtered by correlation id when provided
- Distinction: a workflow type is the definition (graph + activity configs); a workflow is a running instance with persisted state
- SeeAlso: BackgroundTask (implicit), Recipe
