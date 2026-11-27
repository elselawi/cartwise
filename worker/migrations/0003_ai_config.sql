-- Default ai_config. Keys are top-level sections; scripts and the admin API update one row at a time.
-- Generated from plan Appendix B; keep in sync with worker/src/ai/config.ts defaults.
INSERT OR REPLACE INTO ai_config (key, value_json, updated_at) VALUES
  ('version', '1', 1764230400000),
  ('promptVersion', '"2026-11-27.1"', 1764230400000),
  ('decisions_backend', '"jev"', 1764230400000),
  ('kill_switch', 'false', 1764230400000),
  ('jev', '{"enabled":true,"model":"typesafe/jev-1.14","fallbackModel":"typesafe/jev-1.13","endpoints":["/api/alpha/decisions","/api/v1/systemone"],"timeoutMs":5000,"retries":[250,750],"thresholds":{"aisleAccept":0.6,"aisleFlagLow":0.4,"catalogWrite":0.75,"importanceMust":1.35,"importanceShould":0.6,"recurring":0.7,"vague":0.6,"dietConflict":0.7,"duplicate":0.85,"substitutable":0.8,"substituteDietConflict":0.2},"canary":{"items":30,"minAccuracy":0.85,"maxLatencyMs":2000,"disableAfterFailures":2,"enableAfterPasses":3}}', 1764230400000),
  ('llm', '{"chain":["deepseek/deepseek-v4.1-flash-20261017","deepseek/deepseek-v4.1-flash","google/gemma-4-26b-a4b-it"],"pricesPerMillion":{"deepseek/deepseek-v4.1-flash-20261017":{"in":0.3,"out":1.2},"deepseek/deepseek-v4.1-flash":{"in":0.3,"out":1.2},"google/gemma-4-26b-a4b-it":{"in":0.07,"out":0.34}},"maxTokens":{"enrich":900,"market":400,"autocomplete":350,"meal":1200,"substitutes":300},"timeoutMs":20000}', 1764230400000),
  ('image', '{"chain":["recraft/recraft-v4.1-flash-v2","black-forest-labs/flux-3-image-klein","bytedance-seed/seedream-5-0-flash"],"pricePerImageUsd":{"recraft/recraft-v4.1-flash-v2":0.007,"black-forest-labs/flux-3-image-klein":0.008,"bytedance-seed/seedream-5-0-flash":0.018},"size":512,"timeoutMs":90000,"maxAttempts":3}', 1764230400000),
  ('budget', '{"defaultMonthlyUsd":3.0,"warnPct":0.8,"degradePct":0.9,"pausePct":1.0,"userInitiatedReservePct":0.2}', 1764230400000),
  ('limits', '{"housesPerUser":5,"membersPerHouse":10,"listsPerHouse":20,"storesPerHouse":10,"activeItemsPerHouse":1000,"autocompletePerDay":600,"photoRegenPerDay":10,"mealsPerDay":30,"substitutesPerDay":60,"mutationsPerSync":200,"changedRowsPerSync":500}', 1764230400000),
  ('cache', '{"priceFreshDays":45,"autocompleteTtlDays":30,"aliasTtlDays":90,"configTtlSeconds":300,"suggestPrefixMinLength":3}', 1764230400000);
