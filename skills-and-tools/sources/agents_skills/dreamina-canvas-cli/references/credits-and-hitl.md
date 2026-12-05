# Credits and human approval

The credit protocol is a server-enforced spending-ceiling authorization, not a
client warning and not a promise that draft parameters stay unchanged.

## Mental model

```text
save latest draft
  -> authoritative quote
  -> user approves a ceiling when required
  -> server adjudicates against the latest draft before running
  -> run only if latest total <= approved ceiling
```

The user may edit a saved node after the quote. Run uses the latest authoritative
draft. If its latest price stays within the approved ceiling, the same approval
may remain valid; if it exceeds the ceiling, stop and request approval again.

## Required Agent behavior

1. Save the intended node plan before quoting: `node quote` prices saved nodes,
   so an unsaved plan cannot be quoted.
2. Treat `node quote` as read-only information. It does not authorize spending
   and never issues a token.
3. If all items are below the server threshold, run may not require a token.
4. If approval is required, present the itemized quote, total, currency/credit
   unit, and proposed ceiling. Do not approve automatically.
5. Invoke `node confirm --credit-ceiling <n>` only after explicit user approval.
   It exposes a token for ordinary node runs; convenience workflows handle approval internally after the user approves.
6. Pass the resulting opaque token only to the intended `node run --credit-token`.
   Never log it or write it to job state.
7. If the latest authoritative total exceeds the ceiling, return to the user;
   do not silently lower output count or quality.

## Media `--run` runs the same four steps for you

`node create|edit image|video|audio --run` performs save, quote, approve, run in one invocation and pauses
between quote and run. It does not remove the approval requirement — it moves
where you supply the approval:

| How you approve | Meaning |
| --- | --- |
| `--credit-ceiling <n>` | Proceed only when the quote is at most `n`. Stricter than `--yes`; the cap holds unconditionally — a server-side "no confirmation required" does not lift it |
| `--credit-token <t>` | Already approved via `node confirm`; reuse that token |
| interactive `y/N` | The prompt states the amount; answering `n` stops with nothing spent |
| `--yes` | Approves any amount. Use only when the price is genuinely unknowable beforehand |

With none of these on a non-TTY stream, the command stops after the quote and
exits `10`. **The node is already saved and nothing has been charged.** The
failure envelope carries both halves you need:

```json
{
  "error": { "code": "cli.generation_confirmation_required", "requiredAction": "confirm" },
  "creditConfirmation": { "reason": "unconfirmed", "minimumCreditCeiling": 120 },
  "partialData": { "items": [{ "nodeId": "node_xxx", "submitId": "uuid" }] }
}
```

Do not treat this exit as a failed generation. Present the amount to the user,
then resume by reusing **both** identities from `partialData`:

- reusing the same `submitId` replays the first run and does not charge twice;
  a fresh `submitId` is a second run and charges again;
- reusing the same `nodeId` avoids leaving an orphaned node on the canvas.

An absent `minimumCreditCeiling` means the server could not compute occupancy
(`occupancy_unknown`). It is **not** zero — approving zero is guaranteed to be
rejected again. Escalate to the user instead.

Image, video, and audio use this same four-step path. Omit `--run` to save only,
or use `node quote` → `node confirm` → `node run` for a batch or explicit control.

## Image upscale uses its own approval scope

`node upscale image` operates on existing successful image nodes, not their ordinary generation drafts.
It creates a new node and resource per source. Do not use ordinary `node quote/confirm/run` to price or run it.
The command quotes before approval and uses an image-upscale-scoped approval;
an ordinary `node confirm` token is not interchangeable. Explicit ceilings remain binding below the threshold.
Without approval, exit `10` returns `partialData.items[].sourceNodeId/submitId`; no output node has been created.
After approval reuse those submit IDs and the original upscale arguments. Once submitted, use read-only
`operation status/wait` for recovery, not a new submit ID. Default behavior returns acceptance;
`--wait` observes the new resources (10 minutes maximum, 5-second interval by default).
`--dry-run` is local-only and cannot prove source eligibility, price or generation success.

## Batch rules

- A confirmation batch must be fully quotable. A partial total is not a safe
  ceiling for the original batch.
- Keep per-item submit IDs and results even when only part of the batch is
  accepted.
- Persist the authorized credit ceiling with each claimed item so recovery can
  account for already accepted work.
- One failed item must not erase the identities or credit facts of accepted
  items.

## Confirmation versus idempotency

A confirmation token authorizes a spending ceiling; it is not the main duplicate
run defense. Submit IDs and the server's claimed submission records provide
idempotency.

On recovery, replay an already claimed submission before demanding a fresh
token. Only an absent new submission needs a currently valid authorization.

## What to show the user

Show:

- what will run and how many outputs are requested;
- the latest quote and the proposed ceiling;
- any item that could not be quoted;
- whether the request is a new run or recovery of an existing submit ID;
- why a new approval is required.

Do not describe the nominal pre-charge snapshot as final net spend or refund
status unless the release exposes settlement/ledger facts that prove it.
