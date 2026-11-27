import { z } from 'zod';
import type { Env } from '../env';
import { AISLE_CRITERIA, isAisleId, type AisleId } from '../domain/aisles.g';
import { logger } from '../lib/logger';
import type { AiConfig } from './config';
import { saveConfigSection } from './config';
import { JevUnavailableError, TransientError } from './errors';
import { chat, decisions, type CallCtx, type JevQuestion } from './openrouter';
import { LlmDecisionOut, LlmPairOut } from './schemas';
import { DECISION_FALLBACK_SYSTEM } from './prompts';

export interface Household {
  adults: number;
  children: number;
  babies: number;
  pets: number;
  diet: string[];
}

export interface ItemNeed {
  aisle: boolean;
  recurring: boolean;
  diet: boolean;
}

export const Q_ITEM = (need: ItemNeed): Record<string, JevQuestion> => ({
  ...(need.aisle && {
    aisle: {
      type: 'choice',
      instructions:
        'In a typical supermarket or pharmacy chain, in which section would a shopper find `item`? Judge the product itself; ignore brand names and quantities.',
      criteria: [...AISLE_CRITERIA],
    },
  }),
  importance: {
    type: 'score',
    instructions:
      'How important is it to buy `item` on the next shopping trip for the household described in `household`? Consider necessity, whether running out causes real problems, and urgency in `note`.',
    criteria: [
      'Nice to have: a treat or optional extra; nobody is harmed if it waits.',
      'Should buy: a regular household item that will be needed soon.',
      'Must buy: essential or urgent — baby needs, medicine, a staple that has run out, or the note says it is urgent.',
    ],
  },
  ...(need.recurring && {
    recurring: {
      type: 'noul',
      instructions:
        'Is `item` a consumable that a household buys again and again (food, drink, toiletries, cleaning or baby supplies) rather than a durable or one-off purchase?',
    },
  }),
  vague: {
    type: 'noul',
    instructions:
      'Is `item` too vague to be bought as written, or not a purchasable product at all (so the shopper should be asked to clarify)?',
  },
  ...(need.diet && {
    diet_conflict: {
      type: 'noul',
      instructions:
        'Does `item` conflict with any dietary rule listed in `household.diet` (for example halal, kosher, vegetarian, vegan, gluten-free, lactose-free, nut-free)?',
    },
  }),
});

export const Q_SAME = {
  same: {
    type: 'noul' as const,
    instructions:
      'Do `a` and `b` name the same product, so that a shopper would buy only one of them?',
  },
};

export const Q_ALT = {
  substitutable: {
    type: 'noul' as const,
    instructions:
      'Could `alternative` replace `original` for the same everyday use, as a comparable product?',
  },
  diet_conflict: {
    type: 'noul' as const,
    instructions:
      'Does `alternative` conflict with any dietary rule listed in `diet` (for example halal, vegetarian, gluten-free)?',
  },
};

const JevAnswer = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('choice'),
    choice: z.string(),
    probabilities: z.record(z.string(), z.number()),
    confidence: z.number().optional(),
  }),
  z
    .object({
      type: z.literal('score'),
      score: z.number(),
      confidence: z.number().optional(),
    })
    .passthrough(),
  z.object({ type: z.literal('noul'), noul: z.number().min(0).max(1) }),
]);

export interface ItemDecision {
  backend: 'jev' | 'llm';
  aisle?: { id: AisleId; confidence: number };
  importance: { level: 'nice' | 'should' | 'must'; score: number; confidence: number };
  recurring?: number;
  vague: number;
  dietConflict?: number;
}

function levelForScore(score: number, config: AiConfig): { level: 'nice' | 'should' | 'must'; score: number } {
  const s = Math.max(0, Math.min(2, score));
  const t = config.jev.thresholds;
  if (s >= t.importanceMust) return { level: 'must', score: s };
  if (s >= t.importanceShould) return { level: 'should', score: s };
  return { level: 'nice', score: s };
}

function choiceFrom(value: unknown): { id: string; confidence: number } | null {
  const parsed = JevAnswer.safeParse(value);
  if (!parsed.success || parsed.data.type !== 'choice') return null;
  const confidence =
    parsed.data.confidence ?? parsed.data.probabilities[parsed.data.choice] ?? 0;
  return { id: parsed.data.choice, confidence: Math.max(0, Math.min(1, confidence)) };
}

function scoreFrom(value: unknown): number | null {
  const parsed = JevAnswer.safeParse(value);
  if (!parsed.success || parsed.data.type !== 'score') return null;
  return parsed.data.score;
}

function noulFrom(value: unknown): number | null {
  const parsed = JevAnswer.safeParse(value);
  if (!parsed.success || parsed.data.type !== 'noul') return null;
  return parsed.data.noul;
}

/**
 * Answers the typed decision questions, preferring Jev and falling back to the
 * LLM adapter when Jev is disabled, down or rate-limited.
 */
export async function decideItem(
  env: Env,
  ctx: CallCtx,
  input: { nameEn: string; note: string | null; household: Household; need: ItemNeed },
  config: AiConfig,
): Promise<ItemDecision> {
  const state = {
    item: input.nameEn,
    note: input.note,
    household: input.household,
  };
  if (config.jev.enabled && config.decisions_backend === 'jev') {
    try {
      const { answers } = await decisions(env, ctx, { state, questions: Q_ITEM(input.need) }, config);
      const aisle = choiceFrom(answers.aisle);
      const score = scoreFrom(answers.importance);
      if (score === null) throw new JevUnavailableError('Jev returned no importance score');
      const recurrence = noulFrom(answers.recurring);
      const vague = noulFrom(answers.vague) ?? 0;
      const dietConflict = noulFrom(answers.diet_conflict);
      return {
        backend: 'jev',
        aisle: aisle && isAisleId(aisle.id) ? { id: aisle.id, confidence: aisle.confidence } : undefined,
        importance: { ...levelForScore(score, config), confidence: 1 },
        recurring: recurrence ?? undefined,
        vague,
        dietConflict: dietConflict ?? undefined,
      };
    } catch (e) {
      logger.warn('jev.fallback', {
        houseId: ctx.houseId,
        error: (e as Error).message,
        name: (e as Error).name,
      });
    }
  }
  return llmItemDecision(env, ctx, input, config);
}

async function llmItemDecision(
  env: Env,
  ctx: CallCtx,
  input: { nameEn: string; note: string | null; household: Household; need: ItemNeed },
  config: AiConfig,
): Promise<ItemDecision> {
  const fallbackCtx: CallCtx = { ...ctx, feature: 'jev' };
  const user = {
    task: 'item',
    aisles: AISLE_CRITERIA.map((criteria, index) => ({ id: AISLE_IDS_SAFE[index], criteria })),
    state: {
      item: input.nameEn,
      note: input.note,
      household: input.household,
    },
    instructions: {
      aisle: input.need.aisle
        ? 'Pick the single best aisle id from the list.'
        : 'Return aisle null.',
      importance: 'Pick nice, should or must for the next shopping trip.',
      recurring: 'Probability 0..1 that this is a repeatedly bought consumable, or null if not asked.',
      vague: 'Probability 0..1 that the item is too vague or not purchasable.',
      diet_conflict: input.need.diet
        ? 'Probability 0..1 that the item conflicts with the household diet rules.'
        : 'Return null.',
    },
  };
  const { data } = await chat(
    env,
    fallbackCtx,
    {
      system: DECISION_FALLBACK_SYSTEM,
      user,
      schema: LlmDecisionOut,
      schemaName: 'item_decision',
      maxTokens: 300,
      retries: 1,
    },
    config,
  );
  const score = data.importance.level === 'must' ? 2 : data.importance.level === 'should' ? 1 : 0;
  return {
    backend: 'llm',
    aisle:
      data.aisle && isAisleId(data.aisle.id)
        ? { id: data.aisle.id, confidence: data.aisle.confidence }
        : undefined,
    importance: { level: data.importance.level, score, confidence: data.importance.confidence },
    recurring: data.recurring ?? undefined,
    vague: data.vague,
    dietConflict: data.diet_conflict ?? undefined,
  };
}

import { AISLE_IDS } from '../domain/aisles.g';
const AISLE_IDS_SAFE: readonly string[] = AISLE_IDS;

export async function sameProduct(
  env: Env,
  ctx: CallCtx,
  a: string,
  b: string,
  config: AiConfig,
): Promise<{ probability: number; backend: 'jev' | 'llm' }> {
  if (config.jev.enabled && config.decisions_backend === 'jev') {
    try {
      const { answers } = await decisions(env, ctx, { state: { a, b }, questions: Q_SAME }, config);
      const same = noulFrom(answers.same);
      if (same !== null) return { probability: same, backend: 'jev' };
    } catch (e) {
      logger.warn('jev.same_fallback', { houseId: ctx.houseId, error: (e as Error).message });
    }
  }
  const { data } = await chat(
    env,
    { ...ctx, feature: 'jev' },
    {
      system: DECISION_FALLBACK_SYSTEM,
      user: { task: 'same', state: { a, b } },
      schema: LlmPairOut,
      schemaName: 'same_product',
      maxTokens: 120,
      retries: 1,
    },
    config,
  );
  return { probability: data.probability, backend: 'llm' };
}

export async function alternativeGate(
  env: Env,
  ctx: CallCtx,
  original: string,
  alternative: string,
  diet: string[],
  config: AiConfig,
): Promise<{ substitutable: number; dietConflict: number; backend: 'jev' | 'llm' }> {
  if (config.jev.enabled && config.decisions_backend === 'jev') {
    try {
      const { answers } = await decisions(
        env,
        ctx,
        { state: { original, alternative, diet }, questions: Q_ALT },
        config,
      );
      const substitutable = noulFrom(answers.substitutable);
      const dietConflict = noulFrom(answers.diet_conflict);
      if (substitutable !== null && dietConflict !== null) {
        return { substitutable, dietConflict, backend: 'jev' };
      }
    } catch (e) {
      logger.warn('jev.alt_fallback', { houseId: ctx.houseId, error: (e as Error).message });
    }
  }
  const { data } = await chat(
    env,
    { ...ctx, feature: 'jev' },
    {
      system: DECISION_FALLBACK_SYSTEM,
      user: { task: 'alternative', state: { original, alternative, diet } },
      schema: LlmPairOut,
      schemaName: 'alternative',
      maxTokens: 120,
      retries: 1,
    },
    config,
  );
  return {
    substitutable: data.probability,
    dietConflict: data.diet_conflict ?? 0,
    backend: 'llm',
  };
}

const CANARY_ITEMS: Array<{ item: string; aisle: AisleId }> = [
  { item: 'whole milk', aisle: 'dairy_eggs' },
  { item: 'eggs', aisle: 'dairy_eggs' },
  { item: 'tomato', aisle: 'produce' },
  { item: 'banana', aisle: 'produce' },
  { item: 'chicken breast', aisle: 'meat_poultry' },
  { item: 'salmon fillet', aisle: 'seafood' },
  { item: 'white rice', aisle: 'pantry' },
  { item: 'spaghetti', aisle: 'pantry' },
  { item: 'olive oil', aisle: 'pantry' },
  { item: 'corn flakes', aisle: 'breakfast' },
  { item: 'honey', aisle: 'breakfast' },
  { item: 'baking powder', aisle: 'baking' },
  { item: 'ketchup', aisle: 'condiments_spices' },
  { item: 'black pepper', aisle: 'condiments_spices' },
  { item: 'potato chips', aisle: 'snacks_sweets' },
  { item: 'chocolate bar', aisle: 'snacks_sweets' },
  { item: 'orange juice', aisle: 'beverages' },
  { item: 'coffee beans', aisle: 'beverages' },
  { item: 'laundry detergent', aisle: 'household_cleaning' },
  { item: 'dish soap', aisle: 'household_cleaning' },
  { item: 'toilet paper', aisle: 'paper_goods' },
  { item: 'shampoo', aisle: 'personal_care' },
  { item: 'toothpaste', aisle: 'personal_care' },
  { item: 'paracetamol', aisle: 'health_pharmacy' },
  { item: 'vitamin d', aisle: 'health_pharmacy' },
  { item: 'diapers size 3', aisle: 'baby' },
  { item: 'baby formula', aisle: 'baby' },
  { item: 'cat food', aisle: 'pet' },
  { item: 'frozen pizza', aisle: 'frozen' },
  { item: 'ice cream', aisle: 'frozen' },
];

export interface CanaryResult {
  ran: boolean;
  accuracy: number;
  latencyMs: number;
  checked: number;
  disabled: boolean;
  enabled: boolean;
}

export async function runJevCanary(env: Env, config: AiConfig): Promise<CanaryResult> {
  const key = env.SERVICE_OPENROUTER_KEY;
  const base: CanaryResult = {
    ran: false,
    accuracy: 0,
    latencyMs: 0,
    checked: 0,
    disabled: false,
    enabled: config.jev.enabled,
  };
  if (!key) {
    logger.warn('jev.canary_skipped', { reason: 'no_service_key' });
    return base;
  }
  const started = Date.now();
  let correct = 0;
  try {
    for (const sample of CANARY_ITEMS.slice(0, config.jev.canary.items)) {
      const { answers } = await decisions(
        env,
        { houseId: 'canary', feature: 'jev', apiKey: key },
        {
          state: { item: sample.item, note: null, household: { adults: 2, children: 0, babies: 0, pets: 0, diet: [] } },
          questions: Q_ITEM({ aisle: true, recurring: false, diet: false }),
        },
        config,
      );
      const aisle = choiceFrom(answers.aisle);
      if (aisle && isAisleId(aisle.id) && aisle.confidence >= config.jev.thresholds.aisleAccept) {
        if (aisle.id === sample.aisle) correct++;
      }
    }
    const checked = CANARY_ITEMS.slice(0, config.jev.canary.items).length;
    const accuracy = checked > 0 ? correct / checked : 0;
    const latencyMs = Date.now() - started;
    const pass = accuracy >= config.jev.canary.minAccuracy && latencyMs / Math.max(1, checked) <= config.jev.canary.maxLatencyMs;
    const failures = pass ? 0 : (config.jev.consecutiveFailures ?? 0) + 1;
    const passes = pass ? (config.jev.consecutivePasses ?? 0) + 1 : 0;
    let enabled = config.jev.enabled;
    if (failures >= config.jev.canary.disableAfterFailures && enabled) enabled = false;
    if (passes >= config.jev.canary.enableAfterPasses && !enabled) enabled = true;
    const jev = {
      ...config.jev,
      enabled,
      consecutiveFailures: failures,
      consecutivePasses: passes,
    };
    await saveConfigSection(env, 'jev', jev);
    logger[pass ? 'info' : 'warn']('jev.canary', { accuracy, latencyMs, checked, pass, enabled });
    return { ran: true, accuracy, latencyMs, checked, disabled: !enabled, enabled };
  } catch (e) {
    const failures = (config.jev.consecutiveFailures ?? 0) + 1;
    const enabled = failures >= config.jev.canary.disableAfterFailures ? false : config.jev.enabled;
    await saveConfigSection(env, 'jev', { ...config.jev, enabled, consecutiveFailures: failures, consecutivePasses: 0 });
    logger.error('jev.canary_failed', { error: (e as Error).message, failures });
    return { ...base, ran: true, disabled: !enabled, enabled };
  }
}

export function transientOrThrow(error: unknown): never {
  if (error instanceof JevUnavailableError) throw new TransientError(error.message);
  throw error;
}
