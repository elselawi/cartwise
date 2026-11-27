# Cartwise Worker

One Cloudflare Worker (Hono/TypeScript) serving the REST API, the sync endpoint, AI pipelines, WebSocket fan-out, cron jobs and the Flutter web build as static assets.

## Local development

```bash
pnpm install
cp .dev.vars.example .dev.vars          # local-only secrets; never commit
pnpm db:migrate:local
pnpm seed:local                          # 50 cities + demo house
pnpm dev                                 # http://localhost:8787
```

`MAILER=log` prints generated mail to the console. Queue consumers run under `wrangler dev` when the local Queues simulator is available; otherwise items still add and are enriched when the queue is next drained/deployed.

## Design notes

- **Sync**: `POST /api/v1/houses/:hid/sync` applies validated mutations in D1, assigns per-house `seq`, and returns every changed row after the cursor (max 500 rows, `hasMore` when truncated). Per-field LWW uses HLC strings; AI patches never overwrite `*_source='user'` fields. Tombstones are returned to incremental clients and purged after 90 days.
- **Money**: integer minor units + ISO-4217 exponent everywhere. `src/lib/money.ts` is the only converter.
- **Realtime**: one `HouseRoom` Durable Object per house, hibernating WebSockets, `POST /notify` after each commit that bumps `houses.seq`. Clients always pull after reconnect.
- **AI**: one OpenRouter client (`src/ai/openrouter.ts`) with a model fallback chain, strict JSON Schema, one repair attempt, 20s timeout, transient retries. Jev is behind `src/ai/jev.ts` with an LLM adapter fallback and a daily canary. Enrichment is `src/ai/pipeline/enrich.ts`; photos are `src/ai/pipeline/photo.ts` with a CAS so a canonical item is generated once globally.
- **Budgets**: `budgetGate` is 80% warn / 90% degrade / 100% pause. At 90% photos, alternatives and autocomplete pause; enrichment, meals and substitutes continue. Cron flips paused houses back on at UTC month rollover.
- **Key custody**: per-house HKDF-derived AES-256-GCM. Decrypted only inside handlers that call OpenRouter, held in a local variable. The permanent negative test asserts `sk-or-` never appears in a response; non-members get 404 (never 403) on house routes.

## Tests

```bash
pnpm test          # vitest inside the Workers runtime with real D1/KV/R2/DO
pnpm typecheck
```

The suite covers money/quantity/price vectors, HLC, layout learning, restock/nudges, budget arithmetic, crypto, key custody, auth/sessions, roles and IDOR (404), sync ordering/idempotency/resync, the full trip→history→insights flow, AI schema repair and Jev endpoint/LLM fallbacks.

## Runbooks

### 1. Rotate `KEY_ENC_SECRET`

1. `wrangler secret put KEY_ENC_SECRET_PREV` (the old value).
2. `wrangler secret put KEY_ENC_SECRET` (the new value) and deploy.
3. Run `CLOUDFLARE_ACCOUNT_ID=… CLOUDFLARE_API_TOKEN=… D1_DATABASE_ID=… KEY_ENC_SECRET=… KEY_ENC_SECRET_PREV=… pnpm rotate-key-secret`.
4. Verify one house's `/ai-status` and an AI call. Delete `KEY_ENC_SECRET_PREV`.

The script is idempotent: keys already on the new secret are skipped, undecryptable rows are reported and exit code is 1.

### 2. Key compromise (a house key)

Delete the `house_secrets` row, set `houses.ai_state='no_key'`, bump `seq`, write an `audit_events` row (`key_compromised`), notify the owner and ask them to replace the key. Items keep working with local categories; pending items are `blocked` until a valid key returns.

### 3. Model deprecation

The nightly cron calls `GET /api/v1/models` and logs `cron.model_slugs_missing`. Update the relevant `ai_config` row (one `UPDATE ai_config SET value_json=…`) and invalidate `cfg:ai` in KV; no app release.

### 4. DLQ replay

Inspect `cartwise-dlq` in the Cloudflare dashboard or `wrangler queues consumer` logs. Fix the cause (usually a bad item or a persistent provider error), then re-send the message to `cartwise-enrich`/`cartwise-photo`. Enrichment is idempotent by `(houseId,itemId)` and photo generation is CAS-guarded.

### 5. Google sign-in setup

1. In Google Cloud Console create (or pick) a project and configure the OAuth consent screen. Add the production domain as an authorised domain.
2. Create an OAuth client of type **Web application**. Add `<PUBLIC_ORIGIN>/api/v1/auth/google/callback` under **Authorised redirect URIs**. No JavaScript origins are needed: Cartwise uses the server-side code flow. You can also let Firebase Authentication's Google provider create the client for you: enable Google in a Firebase project, open its auto-created Web client in Google Cloud, and add the same redirect URI.
3. Run `GOOGLE_CLIENT_ID=… GOOGLE_CLIENT_SECRET=… pnpm --filter worker configure:google`. The script sets both Worker secrets for the Worker in `wrangler.jsonc` and redeploys.
4. Verify: `curl -s -X POST <PUBLIC_ORIGIN>/api/v1/auth/google/start -H 'content-type: application/json' -d '{}'` returns `200` with an `accounts.google.com` URL. A `503 google_not_configured` means a secret is still missing.
5. For local development add `http://localhost:8787/api/v1/auth/google/callback` to the same client and put the same two values in `worker/.dev.vars`.

### 6. Runaway spend

Set `ai_config.kill_switch=true` (all paid AI stops). Inspect `ai_usage` by house/feature/time, fix the trigger (loop, retry storm, bad batch), then clear the flag. Per-house spend is also capped by `house_spend` + `ai_budget_usd_micros`.

### Restore drill (perform before launch)

1. `wrangler d1 time-travel restore DB --timestamp <iso>` into a scratch database, or export nightly backups: `wrangler d1 export DB --remote --output backup.sql`.
2. Restore R2 keys from the `backups/` lifecycle copy if a photo is missing; catalog photos are regenerable, user photos are not.
3. Point a staging Worker at the restored DB, run `pnpm test` against it and sign in with a demo account.

### Failed deploy

Cloudflare keeps the previous Worker version. `wrangler rollback` returns code to it. Migrations are forward-only; deploy order is migrate → deploy, and destructive changes ship as two releases (add → backfill → switch → drop).

## Configuration

Secrets: `KEY_ENC_SECRET`, `KEY_ENC_SECRET_PREV`, `JOIN_PEPPER`, `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `SERVICE_OPENROUTER_KEY`, optional `SENTRY_DSN`. Production sign-in is Google-only. Everything else lives in `wrangler.jsonc` vars and the D1 `ai_config` table.
