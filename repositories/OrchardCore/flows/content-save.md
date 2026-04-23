---
description: The runtime sequence that persists a ContentItem — handler chain wraps a session save, YesSql commits documents and projections at scope dispose, deferred tasks update external search indexes
tags: [flow, orchardcore, content, persistence, yessql, indexing, handlers]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Content Save Flow

How a [`ContentItem`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/ContentItem.cs#L8-L80) write — create, update, publish, save-draft, remove — traverses the handler chain, stages the document in the YesSql session, commits at scope dispose, and triggers deferred updates to external search indexes.

## Why This Matters

Saving content isn't one call; it's a chain with three failure boundaries (handler cancellation, session commit, deferred task) and two distinct persistence layers (documents with YesSql index projections for relational queries, external search indexes for full-text). Understanding the sequence is the cost of entry for writing [`IContentHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/IContentHandler.cs#L3-L62) implementations, new index providers, or recipe steps that manipulate content transactionally.

| Without this model | With this model |
|--------------------|-----------------|
| Handlers couldn't inject side-effects around the save | Each handler gets paired `-ingAsync`/`-edAsync` hooks with cancellation on the "before" |
| Indexes would drift from documents | YesSql recomputes index rows from documents at every commit — projections by construction |
| External search updates would block writes | Heavy indexing (Lucene, Elasticsearch, AzureAI) is deferred to run after commit in a fresh scope |
| Partial failures would leave inconsistent state | Everything in a scope commits atomically; exceptions roll back the whole unit of work |

## Scope

This flow covers in-request save operations initiated via [`IContentManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/IContentManager.cs#L8-L158) (`CreateAsync`, `UpdateAsync`, `PublishAsync`, `SaveDraftAsync`, `UnpublishAsync`, `RemoveAsync`). [`ImportAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L673-L817) is the same shape with `Importing`/`Imported` events. [`CloneAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L976-L995) and [`RestoreAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L845-L885) are **compositions** — they wrap `Cloning`/`Cloned` or `Restoring`/`Restored` events around internal calls to `CreateAsync`/`UpdateAsync`, so they emit multiple context types per invocation and inherit those sub-operations' handler chains.

## Trigger

A caller with access to `IContentManager` invokes one of the save methods with a `ContentItem`. Callers include:

- MVC controllers ([`OrchardCore.Contents.Controllers.AdminController`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Controllers/AdminController.cs#L30-L907)`.`[`EditPOST`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Controllers/AdminController.cs#L450-L471), etc.)
- API endpoints (`/api/content` POST/PUT)
- Recipe steps ([`ContentStep`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Recipes/ContentStep.cs#L13-L44)`.HandleAsync` during setup or imports)
- Workflow [`CreateContentTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Workflows/Activities/CreateContentTask.cs#L15-L134) / [`PublishContentTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Workflows/Activities/PublishContentTask.cs#L10-L62) / [`DeleteContentTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Contents/Workflows/Activities/DeleteContentTask.cs#L10-L61) activities
- Application code resolving `IContentManager` from the tenant container

## Stages

### 1. Handler chain — "before" phase

**Actor**: [`DefaultContentManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L19-L1264) (method varies by operation)
**Action**:
- Builds an operation-specific context:
  - [`CreateContentContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/CreateContentContext.cs#L3-L10)`(contentItem)` for [`CreateAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L604-L663)
  - [`UpdateContentContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/UpdateContentContext.cs#L3-L14)`(contentItem)` for [`UpdateAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L819-L830)
  - [`PublishContentContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/PublishContentContext.cs#L3-L19)`(contentItem, previous)` for [`PublishAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L376-L428)/[`UnpublishAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L430-L495)
  - [`SaveDraftContentContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/SaveDraftContentContext.cs#L3-L8)`(contentItem)` for [`SaveDraftAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L358-L374)
  - [`RemoveContentContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/RemoveContentContext.cs#L3-L13)`(contentItem, noActiveVersionLeft: true)` for [`RemoveAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L903-L947) — note: source always passes `true` for this parameter regardless of actual version state
- Calls `Handlers.InvokeAsync((handler, ctx) => handler.XxxingAsync(ctx), context, _logger)` — iterates `IEnumerable<IContentHandler> Handlers` in registration order.
- **Cancellation is operation-specific**:
  - `CreateAsync`, `PublishAsync`, `UnpublishAsync`, `RemoveAsync` check `context.Cancel` after the before-phase and return `false`. Messages added to ModelState:
    - Create: `"Creating '{0}' was canceled."` / `"Creating {0} '{1}' was canceled."` (American spelling)
    - Publish: `"Publishing '{0}' was cancelled."` / `"Publishing {0} '{1}' was cancelled."` (British spelling)
    - Unpublish: `"Unpublishing '{0}' was cancelled."` / `"Unpublishing {0} '{1}' was cancelled."`
    - Remove: `"Deletion of '{0}' has been cancelled."` / `"Deleting {0} '{1}' has been cancelled."`
  - Create, Publish, Unpublish wrap the ModelState write in an `_updateModelAccessor.ModelUpdater is not null` null-check. **Remove does not** — a handler cancelling `Remove` when no updater is present will NRE (latent bug in source).
  - `UpdateAsync`, `SaveDraftAsync` do **not** check `context.Cancel` — handlers can't veto these.

**Output**: Handlers have inspected and potentially mutated `contentItem`. For operations that support it, the request may terminate here.
**Failure**: Handler exceptions propagate — the session save below never runs, so no partial persistence.

### 2. Operation-specific state transitions

**Actor**: `DefaultContentManager` (varies)
**Action**:

- **`CreateAsync`**: assigns `ContentItemVersionId` via `_idGenerator.GenerateUniqueId(contentItem)` if empty, sets `Published = true` and `Latest = true` (or `Published = false` when `options.IsDraft`). If `options.IsPublished` after the save, `CreateAsync` fires `Publishing`/`Published` handlers with a `PublishContentContext(contentItem, null)` — but it does **not** check `context.Cancel` on that secondary pass, so a handler cancelling "publish during create" has no effect. The document is already flagged `Published = true` from the initial assignment.
- **`PublishAsync`**: queries the existing published version via `_session.Query<ContentItem, ContentItemIndex>(x => x.ContentItemId == contentItem.ContentItemId && x.Published).FirstOrDefaultAsync()`. If found: calls `_session.SaveAsync(previous, checkConcurrency: true)` *first* (re-enlisting the document), **then** sets `previous.Published = false` — the flag change lands at commit because the re-enlisted document is re-serialised at `SaveChangesAsync`. Sets `contentItem.Published = true`.
- **`UnpublishAsync`**: mirror — flips `Published` to false.
- **`RemoveAsync`**: queries all versions with `Published || Latest` and flips both flags to false on each — **soft delete** (document rows remain for audit/restore).
- **`UpdateAsync`**, **`SaveDraftAsync`**: no additional state transitions beyond what handlers did.

**Output**: In-memory `ContentItem` reflects target state for save.

### 3. Session save (stage into YesSql unit of work)

**Actor**: `ISession` (YesSql) resolved from the tenant container
**Action**: `await _session.SaveAsync(contentItem)` — `PublishAsync`, `UnpublishAsync`, `SaveDraftAsync` pass `checkConcurrency: true`. `CreateAsync`, `UpdateAsync`, `RemoveAsync` do not. For `CreateAsync`, also `_contentManagerSession.Store(contentItem)` which populates the per-scope identity-map cache ([`DefaultContentManagerSession`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManagerSession.cs#L3-L55)).
**Output**: The document write is **staged**, not committed. The session holds a pending write queue; no SQL has been issued. `checkConcurrency: true` doesn't validate immediately — it flags the enlisted document so the version check fires at `SaveChangesAsync` (commit).
**Failure**: `SaveAsync` itself is almost always side-effect-free staging. The pending concurrency check surfaces as a `ConcurrencyException` during commit (stage 7), not here.

### 4. Handler chain — "after" phase

**Actor**: `DefaultContentManager` again, iterating the handler chain in reverse
**Action**: `await ReversedHandlers.InvokeAsync((handler, ctx) => handler.XxxedAsync(ctx), context, _logger)`. `ReversedHandlers` is a cached reverse of `Handlers` to allow symmetric wrapping (first `Creating` → last `Created`).
**Output**: Handlers see the staged-saved item; they register downstream work (notably: `IndexingContentHandler` buffers the item into its scope-local dictionary and ensures a deferred task is registered).
**Failure**: As with phase 1 — exceptions propagate. Session is still staged but not committed; scope dispose will cancel it.

### 5. Index projections staged (YesSql-internal)

**Actor**: The `ISession` + registered `IIndexProvider` implementations
**Action**: Index projection isn't a separate step the caller triggers — it's a property of the YesSql session. On save, the session's registered `IndexProvider<T>` types ([`ContentItemIndexProvider`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/Records/ContentItemIndex.cs#L28-L73), [`AutoroutePartIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Autoroute.Core/Indexes/AutoroutePartIndex.cs#L13-L49)'s provider, [`AliasPartIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Alias/Indexes/AliasPartIndex.cs#L11-L17)'s provider, [`ContainedPartIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Lists/Indexes/ContainedPartIndex.cs#L7-L24)'s provider, [`ContentPickerFieldIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.ContentFields/Indexing/SQL/ContentPickerFieldIndexProvider.cs#L10-L13)'s provider, and every other module-registered index) run their `Describe → For<TIndex>().Map(...)` to compute index rows for the saved document.

For the framework's universal index (`ContentItemIndexProvider`):
```
new ContentItemIndex {
    Latest, Published, ContentType, ContentItemId, ContentItemVersionId,
    ModifiedUtc, PublishedUtc, CreatedUtc, Owner, Author, DisplayText
}
```
with length truncation for `ContentType`, `Owner`, `Author`, `DisplayText` (all capped at 255 chars).

**Output**: Index-row mutations queued alongside the document write in the session.
**Failure**: An index-provider that throws during map will surface at commit time (stage 7).

### 6. Deferred external-indexing task registered

**Actor**: [`IndexingContentHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L15-L199)` : `[`ContentHandlerBase`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement.Abstractions/Handlers/ContentHandlerBase.cs#L3-L91) — one of the handlers fired in stage 4
**Action**: Overrides [`CreatedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L31-L32), [`UpdatedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L34-L35), [`PublishedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L28-L29), [`UnpublishedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L43-L44), [`DraftSavedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L40-L41), [`RemovedAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L37-L38). For each:
- Short-circuits if [`ContentPreviewFeature`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentPreview.Abstractions/ContentPreviewFeature.cs#L6-L9)`.Previewing == true` (preview renders don't index) or `contentItem.Id == 0` (never persisted).
- Stores the item in a scope-local dictionary (`_contentItems` or `_removedContentItems`, keyed by `ContentItemId` so multiple updates in the same scope coalesce to the latest).
- On first such event per scope: `ShellScope.`[`AddDeferredTask`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L417)`(scope => IndexAsync(scope, ...))`. The `_taskAdded` flag prevents duplicates.

**Output**: A task queued to run in a **new** scope after the current scope commits. Nothing executes yet.

### 7. Session commit at scope dispose

**Actor**: `ShellScope.`[`BeforeDisposeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L444-L509) → [`IDocumentStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/Documents/IDocumentStore.cs#L7-L46)`.`[`CommitAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/Documents/IDocumentStore.cs#L45)`()` → YesSql `_session.SaveChangesAsync()`
**Action**: The commit isn't initiated by the content manager — it's wired up when `ISession` is constructed. [`OrchardCore.Data.YesSql/OrchardCoreBuilderExtensions.AddDataAccess`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/OrchardCoreBuilderExtensions.cs#L33-L182) registers `ISession` as scoped, and the factory:
- Calls `shellScope.`[`RegisterBeforeDispose`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L407)`(scope => scope.ServiceProvider.GetRequiredService<IDocumentStore>().CommitAsync())` when the session is created within the shell scope.
- Calls `shellScope.`[`AddExceptionHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L422)`((scope, e) => scope.ServiceProvider.GetRequiredService<IDocumentStore>().`[`CancelAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/Documents/IDocumentStore.cs#L30)`())` for the rollback path.

On `ShellScope.BeforeDisposeAsync`:
- Each `_beforeDispose` callback runs in registration order.
- The `IDocumentStore.CommitAsync()` callback calls `_session.SaveChangesAsync()`, which: opens a DB transaction, writes all queued documents, executes all index-provider `Map` invocations and writes/deletes index rows accordingly, commits the transaction.

**Output**: Documents and index rows are durably persisted in a single atomic transaction.
**Failure**: Any exception during commit propagates; the transaction rolls back; `ExceptionHandler` chain fires `CancelAsync`. The caller of `IContentManager.XxxAsync` already returned — the error surfaces only if the scope-dispose is awaited inside the request path (normally yes, via `ModularTenantContainerMiddleware`).

### 8. Deferred task execution

**Actor**: `ShellScope.BeforeDisposeAsync` (after commit) → [`IShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellHost.cs#L7-L78)`.`[`GetScopeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellHost.cs#L22) → fresh `ShellScope` → [`IndexingContentHandler.IndexAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Handlers/IndexingContentHandler.cs#L102-L198)
**Action**: After `_beforeDispose` callbacks complete, the scope iterates `_deferredTasks`. For each task:
- Calls `shellHost.GetScopeAsync(ShellContext.Settings)` (or `new ShellScope(ShellContext)` as fallback if the shell was released).
- Runs the task under `UsingAsync(async scope => await task(scope), activateShell: false)` — no re-activation, so tenant events don't refire.

For `IndexingContentHandler.IndexAsync`:
- Resolves [`IIndexProfileStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Abstractions/IIndexProfileStore.cs#L6-L120), gets profiles for [`IndexingConstants`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/IndexingConstants.cs#L3-L13)`.ContentsIndexSource`. If none, returns early.
- Resolves `IContentManager` and `IEnumerable<`[`IDocumentIndexHandler`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Abstractions/IDocumentIndexHandler.cs#L6-L9)`>`.
- For each index profile: gets the keyed [`IDocumentIndexManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Abstractions/IDocumentIndexManager.cs#L6-L19) for the profile's `ProviderName` (e.g. `"Lucene"`, `"Elasticsearch"`, `"AzureAI"`). If the keyed service is missing, logs `"No document index manager found for provider '{ProviderName}'."` and continues.
- For each buffered content item: filters by [`ContentIndexMetadata`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Core/Models/ContentIndexMetadata.cs#L3-L10)`.IndexedContentTypes`, by `Culture` (unless `"any"`), and by `IndexLatest`/published flag; builds a [`ContentItemDocumentIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Abstractions/ContentItemDocumentIndex.cs#L6-L18); invokes `IDocumentIndexHandler.`[`BuildIndexAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Indexing.Abstractions/IDocumentIndexHandler.cs#L8)`(buildIndexContext)` across all registered handlers.
- Calls `documentIndexManager.DeleteDocumentsAsync(indexProfile, allContentItemIds)` then `AddOrUpdateDocumentsAsync(indexProfile, documents)` — delete-then-add is the update strategy — then another `DeleteDocumentsAsync` for removed items.

**Output**: External search indexes reflect the committed state.
**Failure**: Task exceptions are caught in `BeforeDisposeAsync`'s per-task `try/catch`, logged as `"Error while processing deferred task '{TaskName}' on tenant '{TenantName}'."`, and dispatched to `scope.`[`HandleExceptionAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L427-L438)`(e)`. The main request has already returned a response — deferred failures don't surface to the caller.

## Termination

- Scope dispose completes. YesSql has committed documents and projected index rows. External search indexes (if configured) have been updated in deferred scopes.
- The new version's row(s) are in the documents table; its projections exist in `ContentItemIndex` and any feature-specific indexes.
- `ContentManagerSession` (`_contentManagerSession`) has cached the new state for the lifetime of the scope — query-by-id calls within the same scope get the new version without a DB round-trip. (See [`DefaultContentManagerSession`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManagerSession.cs#L3-L55).)

## Flow Diagram

```mermaid
sequenceDiagram
    participant Caller as Caller<br/>(controller / recipe / API / workflow)
    participant Mgr as DefaultContentManager
    participant Hdl as Handler chain<br/>(IContentHandler, incl. IndexingContentHandler)
    participant Sess as ISession + IndexProviders
    participant Scope as ShellScope<br/>(BeforeDispose + deferred tasks)
    participant Ext as External index managers<br/>(Lucene / Elasticsearch / AzureAI)

    Caller->>+Mgr: CreateAsync / UpdateAsync / PublishAsync / SaveDraftAsync / RemoveAsync
    Mgr->>+Hdl: XxxingAsync (forward)
    Hdl-->>-Mgr: complete (or context.Cancel = true)

    alt cancellable op AND context.Cancel
        Mgr->>Mgr: add ModelState error via IUpdateModel
        Mgr-->>Caller: return false
    else proceed
        opt PublishAsync
            Mgr->>+Sess: query previous published version
            Sess-->>-Mgr: previous
            Mgr->>+Sess: SaveAsync(previous, checkConcurrency=true)<br/>Published=false
            Sess-->>-Mgr: staged
        end

        Mgr->>+Sess: SaveAsync(contentItem)
        Note over Sess: document write staged<br/>index-provider Map queued<br/>(nothing committed yet)
        Sess-->>-Mgr: staged

        Mgr->>+Hdl: XxxedAsync (reversed)
        Note over Hdl: IndexingContentHandler buffers item<br/>and calls ShellScope.AddDeferredTask<br/>on first such event in scope
        Hdl-->>-Mgr: complete

        Mgr-->>-Caller: return true
    end

    Note over Scope: request continues to scope dispose

    Scope->>+Sess: IDocumentStore.CommitAsync (beforeDispose callback)
    Sess->>Sess: SaveChangesAsync —<br/>transaction opens, documents + index rows written, commit
    Sess-->>-Scope: committed

    Scope->>+Ext: run deferred IndexAsync in fresh scope
    Note over Ext: per IndexProfile —<br/>filter by type/culture/Latest,<br/>BuildIndexAsync, DeleteDocuments + AddOrUpdate
    Ext-->>-Scope: external indexes updated

    %% MEANING: Save = handler chain wrapping a staged write; commit happens at scope dispose; external indexing runs after in a new scope
    %% GOTCHA: Only Create / Publish / Unpublish / Remove honour context.Cancel. Update and SaveDraft do not.
    %% GOTCHA: Index rows are projections — never independently written. They re-materialise from documents at every commit.
    %% GOTCHA: RemoveAsync is a soft delete (flags flip). Document rows remain — enabling Restore and audit history.
```

## Error Handling

| Error | Behaviour |
|-------|-----------|
| Handler's `XxxingAsync` throws | Propagates; session still staged but uncommitted; scope dispose calls `CancelAsync` |
| `context.Cancel = true` in `Creating` / `Publishing` / `Removing` | Method returns false; ModelState error added if [`IUpdateModel`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.DisplayManagement.Abstractions/ModelBinding/IUpdateModel.cs#L6-L14) available; no session writes |
| `context.Cancel` during `Updating` / `DraftSaving` | Ignored — these ops can't be vetoed by handlers |
| Concurrency check fails on `SaveAsync(..., checkConcurrency: true)` | Flagged at save, *detected at commit*. [`DocumentStore`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/Documents/DocumentStore.cs#L8-L151)`.CommitAsync` catches `ConcurrencyException` and dispatches it to `_afterCommitFailure` delegates before rethrowing. Transaction rolls back |
| `IndexProvider.Map` throws at commit | Surfaces during `SaveChangesAsync` at scope dispose; whole transaction rolls back |
| Deferred task (`IndexAsync`) throws | Logged `"Error while processing deferred task ..."`; dispatched to `scope.HandleExceptionAsync`; does not affect already-committed document write |
| Scope exception before commit | `ExceptionHandler` callback runs `CancelAsync`; session rolled back; no writes to DB |
| Missing `IDocumentIndexManager` for a profile's provider | Logged warning `"No document index manager found for provider '{ProviderName}'."`; profile skipped; other profiles continue |

## Verification

| Environment | How |
|-------------|-----|
| Source | Walk [`DefaultContentManager.CreateAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L604-L663) → [`PublishAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L376-L428) → [`UpdateAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L819-L830) → [`RemoveAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/DefaultContentManager.cs#L903-L947). The pattern is explicit: build context → `Handlers.InvokeAsync(...XxxingAsync)` → [op-specific] → `_session.SaveAsync(...)` → `ReversedHandlers.InvokeAsync(...XxxedAsync)`. For commit wiring, open [`OrchardCoreBuilderExtensions.AddDataAccess`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/OrchardCoreBuilderExtensions.cs#L33-L182) — the `services.AddScoped(sp => ...)` block registers the `BeforeDispose` commit and the `ExceptionHandler` cancel. |
| Running tenant | Add a test `IContentHandler` whose `PublishingAsync` logs — triggering a publish from the admin shows the forward-then-reversed pattern in the log. `IndexingContentHandler`'s deferred task is observable as a second "scope opened" log line after the request completes. |
| Debugging "save succeeded but index is stale" | Check the deferred task: exception during `IndexAsync`? No index profile for the content type? Provider module not enabled? The YesSql [`ContentItemIndex`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.ContentManagement/Records/ContentItemIndex.cs#L5-L26) row is always current (projected from document); the *external* search index is what drifts. |
| Debugging "handler fires but change isn't persisted" | Handler may have thrown after `SaveAsync`, or an exception elsewhere in scope triggered `CancelAsync`. Check scope-level logs; [`DocumentStoreCommitException`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/Documents/DocumentStoreCommitException.cs#L6-L26) indicates commit-time failure. |
| Restore after soft-delete | `RemoveAsync` doesn't delete document rows — `_session.Query<ContentItem>(...)` with `Latest == false && Published == false` still finds them. `RestoreAsync` flips the flags back. |

## Related

- [ContentItem](../concepts/ContentItem.md) — the document being saved
- [ContentPart](../concepts/ContentPart.md), [ContentField](../concepts/ContentField.md) — parts/fields may have their own index providers layered onto the same document
- [YesSql](../concepts/YesSql.md) — the store that projects index rows from documents at commit
- [Display Pipeline](display-pipeline.md) — the read-side counterpart
- [Shell Activation](shell-activation.md) — establishes the scope that hosts this flow

*Every save is a scope transaction. The handler chain owns the in-memory story; YesSql owns the document-plus-projections story; deferred tasks own the eventually-consistent external-index story. If these boundaries leak in your code, you've introduced a bug.*
