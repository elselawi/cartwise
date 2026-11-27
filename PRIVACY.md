# Cartwise privacy policy

Last updated: 27 November 2026.

Cartwise is a household shopping list. This policy explains what is stored and what is sent to AI providers.

## What we store

- Account: Google account subject identifier, email address, display name, locale and avatar colour. Cartwise never creates or stores a password.
- Houses: name, country, city, language, household profile and dietary rules you choose.
- Lists, items, trips, purchase history, item preferences and AI usage totals.
- Photos you upload and catalog photos generated for items.
- Session metadata (device label/platform, timestamps). Raw session tokens are never stored — only SHA-256 hashes.

## Sign-in

Cartwise uses Google Sign-In. Google authenticates you and returns your name and email address; Cartwise stores only the Google subject identifier, email and profile fields needed for your account. Google handles your Google password, recovery and two-factor authentication under Google's privacy policy.

## Where it is stored

Cloudflare (Workers, D1, KV, R2, Queues, Durable Objects, Analytics Engine). AI usage is paid directly by the house owner to OpenRouter with the owner's key; the key is encrypted at rest with AES-256-GCM under a per-house HKDF-derived key and is never returned by any API or written to logs.

## What is sent to AI providers

When AI features run: item text, house country/city/language, dietary rules and household profile. When you choose to scan a receipt or photograph your fridge, the photo is sent to the vision model so it can extract products, prices, stock and meal suggestions; the raw photos are not stored by Cartwise, only the extracted receipt lines and your purchase history. We never send email addresses, names, Google account data or another house's key. OpenRouter routes requests to model providers (for example DeepSeek, Google, Recraft, Black Forest Labs, ByteDance) under its own policy.

## Retention

Tombstones are purged after 90 days; purchase history after 24 months (clients sync 12 months); AI usage after 13 months; audit events after 24 months; expired sessions/tokens nightly; invites 30 days after expiry.

## Your rights

Export your data and delete your account inside the app (Me → Export / Delete account). Deleting a sole-member house removes its data and images. Contact privacy@cartwise.app for any request.

## Tracking

No advertising or tracking SDKs. Client error reports contain no personal data and can be disabled in Settings.
