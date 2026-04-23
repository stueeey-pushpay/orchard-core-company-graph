---
description: Workflows pain — halt/resume edge cases, event correlation, content lifecycle event interactions, HTTP workflows at scale, DeleteFinishedWorkflow cleanup failures.
tags: [theme, workflows, event-correlation, http-workflows]
signal_source: ../enriched/signals.csv
captured: 2026-04-23
pain_sources: 228
---

# Workflows

Orchard Core workflows are graphs of activities with halt/resume semantics, correlation ids, and persisted state. Most pain clusters around resumption — workflows that halt correctly but don't resume, activities that execute inline during content events and collide with the triggering save, cleanup that doesn't fire.

## Signal summary

| Metric | Value |
|---|---:|
| Pain sources | 228 |
| Critical | 11 |
| Significant | ~110 |

## Verbatim evidence

### Resumption doesn't fire

> Second event activity in workflow never triggers `CanExecute` method and workflow remains halted.
> — [gh-discussion:orchardcms/OrchardCore#16307](https://github.com/orgs/OrchardCMS/discussions/16307) — github-discussion, critical

### Inline execution during content events

> Update Content task in workflow throws `InvalidOperationException` when updating taxonomy field of a Document content type during `ContentPublishedEvent` because it's executed inline on the same content item.
> — [gh-discussion:orchardcms/OrchardCore#7107](https://github.com/orgs/OrchardCMS/discussions/7107) — github-discussion, critical

> Workflow Unpublish task fails with 'Not the latest version' error when trying to unpublish expired content items.
> — [gh-discussion:orchardcms/OrchardCore#12800](https://github.com/orgs/OrchardCMS/discussions/12800) — github-discussion, critical

### HttpContext-required activities fail from message-driven triggers

> Workflow triggered from Kafka queue fails at `LogTask` due to missing `HttpContext`.
> — [gh-discussion:orchardcms/OrchardCore#16254](https://github.com/orgs/OrchardCMS/discussions/16254) — github-discussion, critical

### Lifecycle / correlation edge cases

> `IWorkflowTypeEventHandler` throws `InvalidOperationException` about MultipleActiveResultSets in `WorkflowTypeRoutesHandler`.
> — [gh-discussion:orchardcms/OrchardCore#17904](https://github.com/orgs/OrchardCMS/discussions/17904) — github-discussion, critical

> Custom Register Form suddenly throws `KeyNotFoundException` for `OrchardCore.Workflows.Models.Workflow` during user validation.
> — [gh-discussion:orchardcms/OrchardCore#11632](https://github.com/orgs/OrchardCMS/discussions/11632) — github-discussion, critical

> Workflow execution results in Faulted status with 'Specified argument was out of range' error when running activities manually.
> — [gh-discussion:orchardcms/OrchardCore#15847](https://github.com/orgs/OrchardCMS/discussions/15847) — github-discussion, critical

### Cleanup / retention

> Workflows with `DeleteFinishedWorkflow` set to true and status 5 (finished) are not being deleted.
> — [gh-discussion:orchardcms/OrchardCore#16657](https://github.com/orgs/OrchardCMS/discussions/16657) — github-discussion, critical

### Bulk operations / scale

> Bulk updating thousands of content items causes database errors when using parallel async batch updates with `ContentManager`. Original sequential workflow timer approach takes too long with large content volumes.
> — [gh-discussion:orchardcms/OrchardCore#8279](https://github.com/orgs/OrchardCMS/discussions/8279) — github-discussion, critical

### Frontend integration

> Unable to connect Orchard Core 1.7.2 workflows with Angular despite trying everything. Workflow Http Request Event not working properly with Angular forms.
> — [so:77426376](https://stackoverflow.com/questions/77426376/orchardcore-1-7-2-workflow-with-angular) — stackoverflow, critical

### PartRecord drift through workflow mutation

> `PartRecord` backing record and `InfoSet` record get out of sync when updating fields via workflows.
> — [so:44323073](https://stackoverflow.com/questions/44323073/orchardcms-infoset-and-partrecord-getting-out-of-sync) — stackoverflow, critical

## Feature requests

- Async-safe content mutation activity (don't run inline during the triggering save)
- Resumption diagnostics — why did this workflow not resume?
- Bulk content mutation primitives for workflows at scale
- Message-bus trigger activities that don't require `HttpContext`

## Recurring failure shape

1. **Inline activity execution during content events** — updating the same item that triggered the event causes `InvalidOperationException` / version conflicts.
2. **Silent non-resumption** — workflow halts on event activity, event fires, nothing happens. No diagnostic surface.
3. **Cleanup doesn't run** — `DeleteFinishedWorkflow` setting honored inconsistently.
4. **Out-of-request triggers** — anything invoking workflows from queues/timers hits `HttpContext`-dependent activities.

## Gaps

- Scale data absent — how workflows behave at 10k+ halted instances is not in this corpus.
- Distributed workflow coordination not discussed publicly.

## Query replay

```sql
SELECT source_id, source_url, platform, severity,
       CAST(coalesce(NULLIF(score,''),'0') AS INTEGER) AS score,
       module_mentioned, pain_points
FROM read_csv('research/customer/enriched/signals.csv', header=true, all_varchar=true)
WHERE pain_points <> '' AND lower(pain_points) LIKE '%workflow%'
ORDER BY CASE severity WHEN 'critical' THEN 4 WHEN 'significant' THEN 3 WHEN 'minor' THEN 2 ELSE 1 END DESC,
         score DESC LIMIT 50;
```
