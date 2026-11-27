# Cartwise

**The AI-first household shopping list.** Type a word; Cartwise files it in the right aisle, ranks its importance, estimates a local price, adds an illustrative photo and watches for a better value. Then it turns the list into an in-store co-pilot.

One Flutter codebase runs on Android, iOS, Web (installable PWA), Windows, macOS and Linux. One Cloudflare Worker (Hono + TypeScript) is the whole backend: D1, KV, R2, Durable Objects, Queues, Images, Email, Rate Limiting and Analytics Engine. AI calls go through OpenRouter with the **house owner's own key**, always server-side.

The full, decided product and engineering specification is [plan.md](./plan.md). This README is the operator's map.

## Quick start

Prerequisites: Node 22+, pnpm 11+, Flutter stable, a Cloudflare account for anything beyond local development.

```bash
pnpm install
pnpm gen                              # regenerate aisles and countries
pnpm gen:seed                         # regenerate the 1,200-item bundled catalog and its D1 migration

# Worker (local D1/KV/R2/Queues/DO under worker/.wrangler)
pnpm --filter worker db:migrate:local
pnpm --filter worker seed:local        # 50 cities + a demo house and two users
pnpm --filter worker dev               # http://localhost:8787

# Flutter
cd app
flutter pub get
flutter gen-l10n
dart compile js -O2 -o web/drift_worker.dart.js web/drift_worker.dart   # only when the drift worker changes
flutter run -d chrome --dart-define=API_ORIGIN=http://localhost:8787
```

Production sign-in is **Google only** (OAuth web client). `seed:local` still creates a demo house for tests, but email/password endpoints are disabled outside the test environment. For local Google sign-in, set `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` in `worker/.dev.vars` and add `http://localhost:8787/api/v1/auth/google/callback` as an authorized redirect URI.

`MAILER=log` prints any locally generated mail to the Worker console. `assets/data/catalog_seed.json` is a curated 1,200-item English + Arabic catalog used for instant offline categorization and autocomplete; `0004_catalog_seed.sql` pre-populates the same catalog in D1 so a fresh deployment has server-side suggestions and `/meta/starter` data before the first AI call.

## AI features

- **Enrichment cache**: catalog items, English aliases, aisle confidence, price estimates per country (45 days), alternatives and generated photos are global caches. Re-adding a known item usually reuses the catalog/aisle/price/photo and only runs the household-specific importance decision.
- **Autocomplete history**: local suggestions merge the seed catalog, purchase history, open items and cached server answers. The server also receives recent purchased item names as context.
- **Receipt scan**: History → scan icon. A receipt photo is sent to the vision model; extracted lines update `purchase_history`, the per-country `price_cache`, matching open-item prices, store names and a `price_alerts` inbox. Raw receipt images are not retained.
- **Fridge meals**: Meals → **Cook from my fridge**. Up to three fridge/pantry photos are analysed and up to five meals are ranked by time and difficulty, with missing ingredients that can be added to the list.
- **Price alerts**: changes of 5 % or more from a scanned receipt appear in the History tab and are stored for the house.

## Verify

```bash
pnpm gen:check                                   # generated code is in sync
pnpm --filter worker typecheck
pnpm --filter worker test                        # unit + Workers-runtime integration tests
cd app && flutter analyze && flutter test
cd app && flutter build web --wasm --no-web-resources-cdn --release
```

CI runs all of the above on every pull request ([.github/workflows/ci.yml](./.github/workflows/ci.yml)).

## Repository map

| Path | Purpose |
|---|---|
| [app/](./app) | Flutter client. UI reads only from drift/SQLite; an outbox drains to `/sync`. |
| [worker/](./worker) | Cloudflare Worker: REST API, sync, AI pipelines, queues, Durable Object, cron. |
| [contracts/](./contracts) | Single sources: 24 aisles, countries, shared quantity/price vectors, AI golden sets. |
| [tool/](./tool) | Code generation for aisles, countries, catalog seed and eval sets. |
| [plan.md](./plan.md) | The v2.0 product/engineering plan and every decision behind it. |

Key generated files (committed; CI fails on drift): `app/lib/core/generated/aisles.g.dart`, `app/assets/data/aisles.json`, `app/assets/data/countries.json`, `worker/src/domain/aisles.g.ts`, `worker/src/domain/countries.g.ts`, `worker/migrations/0002_countries.sql`.

## Configuration

The Worker's non-secret settings live in [worker/wrangler.jsonc](./worker/wrangler.jsonc). Secrets (never in `vars`):

| Secret | Purpose |
|---|---|
| `KEY_ENC_SECRET` | HKDF root for per-house AES-256-GCM key encryption. 32 random bytes, base64url. |
| `KEY_ENC_SECRET_PREV` | Only during rotation. |
| `JOIN_PEPPER` | HMAC pepper for invite codes at rest. |
| `SERVICE_OPENROUTER_KEY` | Canary/seeding only; never used for houses. |
| `SENTRY_DSN` | Optional error reporting. |
| `GOOGLE_CLIENT_ID` | Google OAuth Web application client id. |
| `GOOGLE_CLIENT_SECRET` | Google OAuth client secret; used only for the server-side code exchange. |

Set them with `wrangler secret put <NAME>`. AI model IDs, thresholds, budgets and limits live in the D1 table `ai_config` (seeded by `0003_ai_config.sql`, cached in KV for 5 minutes): a model change is one SQL update, never an app release. The defaults are plan Appendix B.

The Flutter client reads `API_ORIGIN` at build time. Leave it empty for the same-origin production web build; use `http://localhost:8787` for local web; Android emulators use `http://10.0.2.2:8787` by default.

## Deploy

1. Create D1, KV and R2, then fill the IDs in `wrangler.jsonc`; create the queues and DLQ named `cartwise-enrich`, `cartwise-photo`, `cartwise-dlq`.
2. Set `PUBLIC_ORIGIN`; create a Google OAuth **Web application** client with `<PUBLIC_ORIGIN>/api/v1/auth/google/callback` as an authorized redirect URI, then run `GOOGLE_CLIENT_ID=… GOOGLE_CLIENT_SECRET=… pnpm --filter worker configure:google`. Set the other secrets with `wrangler secret put`. Alternatively, enable the Google provider in a Firebase project and use its auto-created **Web client** (add the same redirect URI); Cartwise keeps its server-side flow, so no Firebase SDK is required in the client.
3. Apply migrations: `wrangler d1 migrations apply DB --remote`.
4. The bundled catalog is applied by migration `0004_catalog_seed.sql`. Seed cities with `pnpm --filter worker seed:geo --remote`. Optionally expand the catalog or pre-generate photos with `SERVICE_OPENROUTER_KEY=… pnpm --filter worker seed:catalog --remote` (the app works without this step).
5. Build the web client (`flutter build web --wasm --no-web-resources-cdn --release`) and deploy the Worker; it serves `app/build/web` as static assets from the same origin.
6. Run the day-0 verification in plan §9.7 (model slugs, Jev shape, images, key endpoint).

`worker/README.md` contains the five runbooks (key rotation, key compromise, model deprecation, DLQ replay, runaway spend) and the restore drill.

### Release signing

Android release builds read `app/android/key.properties` when it exists and otherwise fall back to the debug key for local testing. The release workflow writes it from `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`, and fails if the keystore secret is absent, so a store build is never silently signed with a debug key.

For universal links and app links, replace `REPLACE_WITH_RELEASE_SIGNING_CERT_SHA256` in [assetlinks.json](./app/web/.well-known/assetlinks.json) and `REPLACE_WITH_TEAM_ID` in [apple-app-site-association](./app/web/.well-known/apple-app-site-association) with the release certificate and Apple team id.

The iOS job publishes an unsigned `Runner.app`; signing and TestFlight upload require your Apple distribution certificate/App Store Connect credentials (for example via fastlane match). macOS, Windows and Linux artifacts are unsigned archives: sign/notarize and wrap them in DMG/MSIX/AppImage as required by your distribution channel.

## Privacy and licence

Cartwise stores account and household data on Cloudflare and sends item text plus house context to OpenRouter/model providers when AI features run. It never sends emails, names or Google credentials to AI providers. In-app export and account deletion are implemented. Details: [PRIVACY.md](./PRIVACY.md) and `/privacy` (served from the web build).

Apache-2.0. See [LICENSE](./LICENSE).
