---
description: The runtime sequence that takes a registered tenant from dormant to serving — shell context, container, activation events, migrations, pipeline build, dispatch
tags: [flow, orchardcore, shell, tenant, activation, lifecycle, migrations]
source:
  repo: OrchardCMS/OrchardCore
  commit: bae349f3d32cbc33b7d389fd3b38d18f3dea6ff0
---

# Shell Activation Flow

How a tenant wakes up on the first request to serve: its shell context is resolved or built, its service container composed, activation events fire (including automatic migrations), its request pipeline is assembled, and the request is dispatched to it.

## Why This Matters

Shell activation is the mechanism behind multi-tenancy. The host holds no tenant code — each tenant gets its own `IServiceProvider`, its own middleware pipeline, its own migration state. Understanding the activation path is the cost of entry for anything that touches tenant lifecycle: feature toggling, migration authoring, pipeline middleware, background tasks.

| Without this model | With this model |
|--------------------|-----------------|
| One tenant's misbehaving service could poison the host | Tenant containers are isolated; one tenant's failure doesn't affect others |
| Pipeline is static — can't enable/disable features per tenant | Each tenant composes its own pipeline from its own enabled features |
| Migrations would need a coordinator across all tenants | Each tenant runs its own pending migrations on activation |

## Scope

This flow covers activation of an **already-registered**, **non-uninitialized** tenant. First-time setup (creating the tenant from scratch, running the setup recipe) is a separate flow driven by [`SetupService`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Setup.Core/Services/SetupService.cs#L25-L290)`.`[`SetupAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Setup.Core/Services/SetupService.cs#L89-L111) — a few of its steps are noted where they intersect activation.

## Trigger

An HTTP request reaches the host-level pipeline. [`ModularTenantContainerMiddleware`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/ModularTenantContainerMiddleware.cs#L11-L70) sits early in that pipeline and is invoked.

## Stages

### 1. Tenant resolution

**Actor**: [`ModularTenantContainerMiddleware.Invoke`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/ModularTenantContainerMiddleware.cs#L27-L69)`(HttpContext)`
**Action**:
- Calls `_shellHost.`[`InitializeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L54-L75)`()` — idempotent (`_initialized` flag + `_initializingSemaphore` with double-check). On first call, [`PreCreateAndRegisterShellsAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L335-L374) creates [`ShellContext`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContext.cs#L9-L393)`.PlaceHolder { PreCreated = true }` entries for each loaded tenant and registers them in [`IRunningShellTable`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IRunningShellTable.cs#L5-L10). Real `ShellContext` instances are built lazily on the first matching request. If the Default tenant isn't running, a setup context is built and registered instead.
- Calls `_runningShellTable.Match(httpContext)` → [`ShellSettings`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/ShellSettings.cs#L14-L199) for the matched tenant (by host/prefix), or `null`.
- Checks `shellSettings.IsInitializing()` — tenant in the middle of setup: respond `503 Service Unavailable` with `Retry-After: 10` header and body `"The requested tenant is currently initializing."`; stop.
- Calls `httpContext.UseShellScopeServices()` so `HttpContext.RequestServices` resolves from the tenant container.
- Calls `_shellHost.`[`GetScopeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L124-L148)`(shellSettings)` → [`ShellScope`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L12-L611) wrapping the tenant's `ShellContext`.
- Sets [`ShellContextFeature`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/ShellContextFeature.cs#L9-L25) on `httpContext.Features` (carries `ShellContext`, `OriginalPath`, `OriginalPathBase` through the request).

**Output**: A `ShellScope` ready to be used; `ShellContextFeature` attached.
**Failure**: No matching tenant (`shellSettings is null`) — request not served (next middleware never called; 404 from downstream if any).

### 2. Shell context resolution

**Actor**: [`ShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L16-L551)`.GetScopeAsync(ShellSettings)` → [`ShellHost.GetOrCreateShellContextAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/ShellHost.cs#L80-L119)`(ShellSettings)` → [`ShellContext.CreateScopeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContext.cs#L80-L99)`()`
**Action**: `GetScopeAsync` is the public entry and has its own outer retry loop around released contexts. It calls `GetOrCreateShellContextAsync` to obtain a context, then `shellContext.CreateScopeAsync()` to open a scope on it; if that returns null (context was released between fetch and scope creation), it retries.

Inside `GetOrCreateShellContextAsync` (inner loop):
- Fast path: `_shellContexts.TryGetValue(settings.Name, out shell)` hits → return.
- Miss: acquire a per-tenant `SemaphoreSlim` from `_shellSemaphores`, re-check the dict (double-checked locking), then if `!settings.HasConfiguration()` reload settings via [`IShellSettingsManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellSettingsManager.cs#L3-L39)`.LoadSettingsAsync`, then `CreateShellContextAsync(settings)` and `AddAndRegisterShell(shell)`.
- If the returned context's `Released` flag is set: remove it from the dict, loop again.

**Output**: A live `ShellScope` wrapping the tenant's `ShellContext`.
**Failure**: Construction errors bubble up from the factory (see stage 3).

### 3. Shell context creation (cold path)

**Actor**: [`ShellContextFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/Builders/ShellContextFactory.cs#L9-L134)`.`[`CreateShellContextAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/Builders/ShellContextFactory.cs#L28-L52)`(ShellSettings)`
**Action**:
- Builds a **throwaway context with an empty descriptor** via `CreateDescribedContextAsync(settings, new `[`ShellDescriptor`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Descriptor/Models/ShellDescriptor.cs#L8-L24)`())` — this temp container exists only to let us resolve [`IShellDescriptorManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Descriptor/IShellDescriptorManager.cs#L8-L23) and read the persisted descriptor.
- In a [`UsingServiceScopeAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L237-L241) block: resolves `IShellDescriptorManager.GetShellDescriptorAsync()` → `currentDescriptor`.
- If `currentDescriptor is not null`: marks the temp context `WithSharedSettings()` and disposes it; rebuilds the real context via `CreateDescribedContextAsync(settings, currentDescriptor)` with the actual feature list.
- If null (first-run bootstrap — tenant has no descriptor persisted yet): returns the throwaway context as the working context.

**Output**: `ShellContext { Settings, Blueprint, ServiceProvider }`.
**Failure**: Exceptions are logged with `"Error occurred while creating described context for tenant '{TenantName}'"` and rethrown.

### 4. Container composition

**Actor**: [`ShellContextFactory.CreateDescribedContextAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/Builders/ShellContextFactory.cs#L66-L116)`(ShellSettings, ShellDescriptor)`
**Action**:
- Increments `settings._shellCreating` (reference count preventing disposal mid-build).
- `await settings.EnsureConfigurationAsync()`.
- `_compositionStrategy.ComposeAsync(settings, shellDescriptor)` → [`ShellBlueprint`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/Models/ShellBlueprint.cs#L11-L17) (the feature-to-type map: which modules/features contribute which services).
- `_shellContainerFactory.CreateContainerAsync(settings, blueprint)` → tenant `IServiceProvider` (this resolves each feature's [`IStartup`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IStartup.cs#L11-L37)/[`StartupBase`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/StartupBase.cs#L7-L27)`.ConfigureServices`).
- Resolves `IOptions<`[`ShellContainerOptions`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContainerOptions.cs#L3-L9)`>.Initializers` and `await initializeAsync(provider)` for each.
- Returns the constructed `ShellContext`.
- `finally`: decrements `_shellCreating`.

**Output**: A fully-built tenant container with all feature services registered.
**Failure**: Logged + rethrown. The partially-built context won't be cached (caller sees the exception before `AddAndRegisterShell`).

### 5. Scope entry and activation

**Actor**: `ModularTenantContainerMiddleware` calls `shellScope.UsingAsync(async scope => { await _next.Invoke(httpContext); ... })` (default `activateShell: true`).
Entry point is [`ShellScope.UsingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L247-L284) → [`ActivateShellInternalAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L302-L350).

**Action**:
- `if (ShellContext.IsActivated) return;` — already activated, skip.
- `if (_state.HasFlag(`[`ShellScopeStates`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L604-L610)`.ServiceScopeOnly)) return;` — this flag is set only by `UsingServiceScopeAsync` entry (not plain `UsingAsync`), so this branch fires for service-scope-only usage (e.g. background work).
- `var (locker, locked) = await ShellContext.`[`TryAcquireShellActivateLockAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContextExtensions.cs#L13-L35)`();` — a single call to [`ILock`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Locking/ILock.cs#L3-L21)`.`[`TryAcquireLockAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Locking/ILock.cs#L15)`("SHELL_ACTIVATE_LOCK", timeout, expiration)` with `ShellActivateLockTimeout` / `ShellActivateLockExpiration` from [`ShellContextOptions`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Builders/ShellContextOptions.cs#L3-L30). Retry-with-backoff (delay capped at ~10s) is internal to the lock implementation ([`LocalLock`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Locking/LocalLock.cs#L9-L222) for single-node, [`RedisLock`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore.Modules/OrchardCore.Redis/Services/RedisLock.cs#L13-L207) or equivalent when distributed).
- On `!locked`: re-check `ShellContext.IsActivated` — if another thread won the race and activated in the meantime, return silently. Otherwise → `throw new TimeoutException($"Failed to acquire a lock before activating the tenant: {ShellContext.Settings.Name}");`
- Opens a nested `new ShellScope(ShellContext).UsingAsync(async scope => { ... }, activateShell: false)` — important: passes `false` to prevent recursive activation.
- Inside the nested scope: resolves `IEnumerable<`[`IModularTenantEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IModularTenantEvents.cs#L5-L12)`>` from `scope.ServiceProvider`.
- `foreach (var tenantEvent in tenantEvents) await tenantEvent.ActivatingAsync();` — in registration order.
- `foreach (var tenantEvent in tenantEvents.Reverse()) await tenantEvent.ActivatedAsync();` — in reverse order.
- Set `ShellContext.IsActivated = true`.

**Output**: All `IModularTenantEvents` have fired their `ActivatingAsync`/`ActivatedAsync` for this shell. `ShellContext.IsActivated` latched.
**Failure**: `TimeoutException` if lock acquisition fails AND shell isn't activated by another thread in the meantime. Event handler exceptions propagate — a failed `ActivatingAsync` aborts the request and leaves `IsActivated = false` (next request retries).

### 6. Automatic migrations (one of the activating events)

**Actor**: [`AutomaticDataMigrations`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/AutomaticDataMigrations.cs#L11-L49)` : `[`ModularTenantEvents`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/ModularTenantEvents.cs#L5-L28) — its [`ActivatingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/AutomaticDataMigrations.cs#L34-L48)`()` is one of the implementations invoked in stage 5.
**Action**:
- `if (!_shellSettings.IsUninitialized())` — skip migrations during setup.
- Resolves [`IDataMigrationManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.Abstractions/IDataMigrationManager.cs#L6-L29) from `_serviceProvider` and calls `UpdateAllFeaturesAsync()`.
- [`UpdateAllFeaturesAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/Migration/DataMigrationManager.cs#L137-L152) iterates features returned by `GetFeaturesThatNeedUpdateAsync()` and calls `UpdateAsync(featureId)` on each; each call is wrapped in `try/catch (Exception ex) when (!ex.IsFatal())` with `_logger.LogError(ex, "Could not run migrations automatically on '{FeatureName}'", featureId)`.
- Per-feature [`UpdateAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/Migration/DataMigrationManager.cs#L165-L265)`(featureId)`:
  - Skip if already processed (idempotency within this scope).
  - Recursively process feature dependencies first (`_extensionManager.GetFeatureDependencies(featureId)`).
  - For each [`IDataMigration`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql.Abstractions/IDataMigration.cs#L9-L16) in the feature:
    - Attach a fresh `SchemaBuilder` with a new transaction.
    - Read the stored version from the [`DataMigrationRecord`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/Records/DataMigrationRecord.cs#L6-L25) (YesSql document).
    - `if (current == 0)`: find `Create`/`CreateAsync` via reflection (`GetCreateMethod`); if null, log warning `"The migration '{Name}' for '{FeatureName}' does not contain a proper Create or CreateAsync method."` and `continue` to the next migration. Otherwise invoke; `current = return value`.
    - Loop `UpdateFromN`/`UpdateFromNAsync` methods indexed by version (`CreateUpgradeLookupTable`) — each iteration logs `"Applying migration for '{Migration}' in '{FeatureId}' from version {Version}."` at Information level, then invokes the method; the return value is the next version number.
    - After the update loop, `if (current == 0)` (no create/update method succeeded): `return` without setting `dataMigrationRecord.Version` — the feature's record stays at its prior state.
    - Otherwise: `dataMigrationRecord.Version = current`.
    - On exception: log `"Error while running migration version {Version} for '{Migration}' in '{FeatureId}'."` and `await _session.CancelAsync()`.
    - `finally`: `await _session.SaveAsync(_dataMigrationRecord)` — persist whatever version reached.

**Output**: Tenant schema matches the latest migration version for every enabled feature.
**Failure**: Per-feature migration errors are logged at `UpdateAllFeaturesAsync` level and do not abort other features. The per-feature `finally` persists partial progress. Fatal exceptions propagate (the `when (!ex.IsFatal())` filter).

### 7. Pipeline build (first request only)

**Actor**: [`ModularTenantRouterMiddleware`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/ModularTenantRouterMiddleware.cs#L12-L58)`.`[`Invoke`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/ModularTenantRouterMiddleware.cs#L19-L57)`(HttpContext)` (next in the host pipeline, running inside the shell scope opened at stage 5).
**Action**:
- Pulls `ShellContext` from the `ShellContextFeature` set at stage 1.
- If `shellContext.Settings.RequestUrlPrefix` is set: appends `RequestPathBase` to `Request.PathBase`, strips the prefix from `Request.Path`.
- If `!shellContext.`[`HasPipeline`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Extensions/ShellContextExtensions.cs#L25)`()`: `await shellContext.`[`BuildPipelineAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/Extensions/ShellPipelineExtensions.cs#L23-L39)`()` — constructs the tenant's own middleware pipeline by invoking each feature's `IStartup.Configure` / [`IAsyncStartup`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Modules/IAsyncStartup.cs#L9-L18)`.ConfigureAsync` in order (`StartupBase` derivatives have `Order` and `ConfigureOrder` for sequencing).
- `await shellContext.Pipeline.Invoke(httpContext)` — dispatches into the tenant-owned middleware chain.

**Output**: `shellContext.Pipeline` populated; request enters the tenant pipeline.
**Failure**: Startup exceptions during `ConfigureAsync` propagate; the pipeline isn't cached (`HasPipeline()` stays false), so the next request will retry.

### 8. Tenant-pipeline dispatch

**Actor**: `shellContext.Pipeline` (MVC / endpoint routing / module-registered middleware)
**Action**: The request traverses the tenant's middleware chain, resolves services from the tenant container, hits a controller/page/endpoint, produces a response.
**Output**: HTTP response written.
**Failure**: Two paths depending on whether the exception surfaced.
- *Handled exceptions* (caught downstream, surfaced via `IExceptionHandlerFeature`): `ModularTenantContainerMiddleware`'s delegate runs `var feature = httpContext.Features.Get<IExceptionHandlerFeature>();` after `_next.Invoke` returns and, if `feature?.Error is not null`, calls `await scope.HandleExceptionAsync(feature.Error)`.
- *Unhandled exceptions* propagating out of the `UsingAsync` delegate: `ShellScope.UsingAsync` has its own `catch (Exception e) { await HandleExceptionAsync(e); throw; }` block that dispatches to the same handler and rethrows.

## Termination

- The `UsingAsync` delegate reads `IExceptionHandlerFeature` for handled errors (see stage 8); `UsingAsync` itself catches unhandled propagating exceptions.
- `finally` block calls [`TerminateShellInternalAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L515-L540)`()` — this disposes the scope (scoped services like `ISession` dispose). It fires `TerminatingAsync`/`TerminatedAsync` on `IModularTenantEvents` only when this is the shell's *last* scope and the shell is released; otherwise the events don't run and `ShellContext` stays cached with `IsActivated = true`.
- The next request for this tenant reuses the cached `ShellContext`, opens a new `ShellScope`, and skips activation (short-circuit at `if (ShellContext.IsActivated) return;`).

Shell context is released (requiring full re-activation on next request) when:
- `shellContext.Released` is set — e.g. after [`IShellHost`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellHost.cs#L7-L78)`.`[`ReleaseShellContextAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/IShellHost.cs#L43), a settings update, or a feature enable/disable that requires rebuilding the container.
- `IShellHost.`[`ReloadAllShellContextsAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Extensions/ShellHostExtensions.cs#L34-L40)` / `[`ReleaseAllShellContextsAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Extensions/ShellHostExtensions.cs#L46-L52) is called.

## Flow Diagram

```mermaid
sequenceDiagram
    participant Req as HTTP Request
    participant Container as ModularTenantContainerMiddleware
    participant Host as ShellHost + ShellContextFactory
    participant Scope as ShellScope
    participant Evts as IModularTenantEvents<br/>(incl. AutomaticDataMigrations<br/>→ DataMigrationManager)
    participant Router as Router + tenant Pipeline

    Req->>+Container: Invoke(httpContext)
    Container->>+Host: InitializeAsync (once) and Match
    Host-->>-Container: ShellSettings (or null)

    alt IsInitializing
        Container-->>Req: 503 with Retry-After=10s
    else running tenant
        Container->>+Host: GetScopeAsync
        opt cache miss or Released
            Note over Host: two-phase build —<br/>empty descriptor → read persisted →<br/>ComposeAsync → CreateContainerAsync
        end
        Host-->>-Container: ShellScope

        Container->>+Scope: UsingAsync (activateShell=true)
        opt not IsActivated
            Scope->>Scope: TryAcquireShellActivateLockAsync
            Scope->>+Evts: ActivatingAsync (forward)
            loop per feature needing update
                Note over Evts: UpdateAsync —<br/>process dependencies first,<br/>then Create/UpdateFromN by version
            end
            Evts-->>-Scope: done
            Scope->>+Evts: ActivatedAsync (reversed)
            Evts-->>-Scope: done
            Note over Scope: IsActivated = true
        end

        Scope->>+Router: _next.Invoke
        opt not HasPipeline
            Note over Router: BuildPipelineAsync —<br/>iterate each feature IStartup.Configure
        end
        Router->>Router: Pipeline.Invoke(httpContext)
        Router-->>-Scope: response
        Scope-->>-Container: scope dispose
        Container-->>-Req: HTTP response
    end

    %% MEANING: One-shot lazy activation on first request to a tenant; warm path skips everything except scope creation
    %% GOTCHA: Per-feature migration errors are logged (try/catch when !IsFatal) and other features continue
    %% GOTCHA: Pipeline-build errors don't populate HasPipeline, so the next request retries the build
    %% GOTCHA: Scope dispose only fires TerminatingAsync/TerminatedAsync on the shell's LAST scope when shell is released
```

## Error Handling

| Error | Behaviour |
|-------|-----------|
| No matching tenant | `_runningShellTable.Match` returns null; middleware returns without calling `_next` |
| Tenant initializing | `503 Service Unavailable`, `Retry-After: 10` header |
| Shell context build error | Logged, rethrown; context not cached; next request retries cold path |
| Activation lock timeout | `TimeoutException` — unless another thread completed activation in the meantime |
| `ActivatingAsync` / `ActivatedAsync` handler throws | Propagates; `IsActivated` stays false; next request retries activation |
| Per-feature migration error | Caught by [`UpdateAllFeaturesAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/Migration/DataMigrationManager.cs#L137-L152) wrapper, logged, other features continue |
| Migration method throws mid-`UpdateFromN` | `_session.CancelAsync()` rolls back uncommitted work; `_session.SaveAsync(_dataMigrationRecord)` in `finally` persists the last-successful version so re-runs resume from there |
| Pipeline build error | Propagates; `HasPipeline()` stays false; next request retries |
| Downstream pipeline exception | Captured via `IExceptionHandlerFeature`, dispatched through `scope.`[`HandleExceptionAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L427-L438) |

## Verification

| Environment | How |
|-------------|-----|
| Source | Read [`ModularTenantContainerMiddleware.Invoke`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Modules/ModularTenantContainerMiddleware.cs#L27-L69) end-to-end; then [`ShellScope.UsingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L247-L284) → [`ActivateShellInternalAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Abstractions/Shell/Scope/ShellScope.cs#L302-L350); then [`AutomaticDataMigrations.ActivatingAsync`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/AutomaticDataMigrations.cs#L34-L48). The four stages (tenant match → context build → activation → pipeline) are explicit in source in that order. |
| Running tenant | Info log `"Creating shell context for tenant '{TenantName}'"` from [`ShellContextFactory`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore/Shell/Builders/ShellContextFactory.cs#L9-L134) marks the cold path. `"Updating feature '{FeatureName}'"` and per-version `"Applying migration for '{Migration}' in '{FeatureId}' from version {Version}."` from [`DataMigrationManager`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data.YesSql/Migration/DataMigrationManager.cs#L14-L375) confirm migrations ran. Toggling the tenant's "Reload" action in the admin forces a release and you can observe re-activation on the next request. |
| Debugging activation hangs | Breakpoint `ActivateShellInternalAsync` — a lock timeout is the classic symptom when one handler holds the scope (e.g. a sync-over-async call inside `ActivatingAsync`). Check `ShellContext.IsActivated` and the lock holder. |
| Debugging stuck migrations | [`DataMigrationRecord`](https://github.com/OrchardCMS/OrchardCore/blob/main/src/OrchardCore/OrchardCore.Data/Migration/Records/DataMigrationRecord.cs#L6-L25) (YesSql document) stores the last-persisted version per migration class, per tenant. Query it to see which feature is stuck; re-examine `UpdateFromN` for the version after. Manual override: edit the record, but at your own risk — migrations are forward-only. |

## Related

- [Tenant](../concepts/Tenant.md) — the unit being activated
- [Module](../concepts/Module.md), [Feature](../concepts/Feature.md) — what the blueprint composes from
- [Migration](../concepts/Migration.md) — what `AutomaticDataMigrations` runs
- [Recipe](../concepts/Recipe.md) — the setup counterpart (one-time, not activation)
- [YesSql](../concepts/YesSql.md) — where `DataMigrationRecord` lives

*Activation is lazy: the tenant pays the cost on the first request that hits it, and nothing before. Cold path cost = blueprint compose + container build + events + pending migrations + pipeline build. Warm path cost = scope construction only.*
