# Recovery and idempotency

Use this reference after timeout, process interruption, transport loss, partial
batch response, or an uncertain terminal result.

For authentication failures, follow [the authentication recovery flow](authentication.md) before resuming the same operation.

## Freeze identity before effects

- node save: retain the Node ID and update ID declared by the release;
- node run: retain one submit ID per input item;
- long operation: retain the returned operation reference;
- final selection: retain the chosen Resource ID.

Do not create a new identity just because the first response was lost.

For a `node run` result, each `data.items[].submitId` is the exact `<operation-ref>` accepted by
`operation status` and `operation wait`. Observe the same work with
`operation wait <submitId> --project-id <projectId>`; do not pass the Node ID or mint another UUID.

## Recovery decision table

| Observation | Action |
| --- | --- |
| operation is still `running` | continue observing the same operation reference |
| local wait budget expired | return resumable state (exit `20`); the server task may still run |
| media `--run --wait` was accepted, but status queries failed | retain `partialData.items[0].nodeId`, `submitId`, and `state=ACCEPTED`; continue with `operation wait <submitId> --project-id <projectId>`, not create/edit/run |
| a plain node create/edit save failed or its response was lost | inspect the node and draft before retrying with the original node/update identity and source declaration. A target link may remain even if the draft did not save; do not unlink it automatically. |
| **media `--run` exited `10` after the quote** | the node is saved and nothing was charged. Reuse **both** `partialData.items[0].nodeId` and `submitId`; supply an approval and rerun |
| submit response was lost | inspect read-only with the same submit ID; **do not replay the run** — the original request may never have reached the server, so a replay becomes a first submission and really charges |
| submit is already `completed` / `in_progress` | replay its recorded result; do not demand a new confirmation |
| no submission exists and authorization expired | re-quote and ask for approval if required |
| item is terminally `rejected` (e.g. timeline clips over the limit, overlapping audio, or a material/type mismatch) | fix the input or plan; blind retry is useless |
| referenced upstream material has an existing generation still in progress (can occur with a generation reference or a timeline clip) | retain its original submit ID and wait with `--wait` / `operation wait` for a usable output; do not submit another generation for that source |
| referenced upstream node has never been submitted for generation and has no output | there is no submit ID to wait on; generate that source within the user's authorized scope, then continue the downstream operation after a usable output exists |
| **submission state is `absent`** | do not infer that nothing ran: the record can have expired. Inspect canvas or the credit ledger before any resubmission |
| identity cannot yet be resolved and the submission was `accepted` | keep state `unknown` and require resume; never report empty success, and do not resubmit |

Status/inspection must remain read-only. It must not launch generation merely to
discover a missing Resource ID.

Wait retries a transient status-query failure at most twice, at the polling interval, within
the original timeout; it never repeats save, quote, confirm, or run. `--timeout 0` queries once.
After an accepted media submission, exhausted transient errors, timeout, or interruption return
`ok=false`, exit `20`, `class=operation_incomplete`, `retryable=false`, and `requiredAction=resume`.
This means the original create/edit/run must not be retried; a new read-only `operation wait`
with the returned submit ID is safe. Keep the original region and environment. Acceptance is
not proof that generation finished. The status error code and available log IDs remain diagnostic.
Authentication, permission, upgrade, and invalid-response errors are not automatically retried
or converted to `resume`: follow their original `requiredAction`, then observe the same submit ID.

**`absent` and `unknown` are not synonyms and live on different axes, but neither alone
authorizes an automatic resubmit.** `absent` is a submission-fact state (whether the submission
exists on the server at all) and can mean the record has expired; `unknown` is a per-item verdict
(whether this output was accepted or rejected) and means the service cannot establish a safe
conclusion. Decide from the full submission fact and external evidence, never by guessing from
local state.

## Batch recovery

Create submit IDs for the entire batch before the request. Preserve an
equal-length, input-order result vector. A transport failure must not discard the
identities of later items.

A batch run accepts a submit ID **per item**: equal in count to the node list and
corresponding position by position. Generating them yourself and persisting them first is what
makes "the response was lost, resend it unchanged" possible — when you let the CLI generate
them, that set of IDs only lives inside this process, and killing the process loses them for
good, so a rerun becomes a second run and charges again.

A count mismatch, a duplicate, an empty value, or a non-UUID value exits with an invalid-input
error **before the run request is sent**: nothing runs and nothing is charged. Such input errors
therefore need no recovery flow — fix the arguments and rerun.

Classify each item independently as `accepted`, `rejected`, or `unknown` (the run verdict axis),
and as `pending` / `running` / `succeeded` / `failed` (the resource axis). These are observations
on different axes, not one enum. Recover `unknown` items with their original submit IDs; do not
rerun accepted items under new IDs.

## Local job state

Write state atomically and keep it user-readable only. Store the minimum needed
to resume: region, canvas, business keys, Node IDs, update IDs, submit IDs,
operation references, and selected Resource IDs.

Never store credentials, signed URLs, provider payloads, access material, or
credit-confirmation tokens.

## Completion rule

An empty resource set is not “all succeeded.” Completion requires a positive,
terminal resource fact for every required output. See
[completion-and-validation.md](completion-and-validation.md).
