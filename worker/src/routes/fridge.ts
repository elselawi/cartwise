import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { assertFeatureAllowed } from '../ai/budget';
import { BudgetError } from '../ai/errors';
import { chat } from '../ai/openrouter';
import { loadAiConfig } from '../ai/config';
import { dailyFeatureCount, promptContext } from '../ai/pipeline/common';
import { FridgeMealsOut } from '../ai/schemas';
import { FRIDGE_SYSTEM, userMessage } from '../ai/prompts';
import { getHouseKey } from './ai';
import { aiUnavailable } from '../lib/errors';
import { rateLimit } from '../middleware/rateLimit';
import { logger } from '../lib/logger';

export const fridgeRoutes = new Hono<AppEnv>();

const FridgeBody = z.object({
  images: z
    .array(z.string().startsWith('data:image/').max(4_000_000))
    .min(1)
    .max(3),
  servings: z.number().int().min(1).max(20).optional(),
});

fridgeRoutes.post('/:hid/meals/fridge', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const body = await readJson(c, FridgeBody);
  const house = c.get('house');
  const config = await loadAiConfig(c.env);
  try {
    await assertFeatureAllowed(c.env, house, 'fridge', config);
  } catch (e) {
    if (e instanceof BudgetError) throw aiUnavailable('paused_budget');
    throw e;
  }
  const used = await dailyFeatureCount(c.env, house.id, 'fridge');
  if (used >= config.limits.fridgeMealsPerDay) {
    return c.json({ error: { code: 'rate_limited', message: 'Daily fridge-meal limit reached' } }, 429);
  }

  const apiKey = await getHouseKey(c.env, house.id);
  const context = await promptContext(c.env, house);
  const { data } = await chat(
    c.env,
    { houseId: house.id, userId: c.get('userId'), feature: 'fridge', apiKey },
    {
      system: FRIDGE_SYSTEM,
      user: userMessage(context, { task: 'fridge', servings: body.servings ?? null }),
      schema: FridgeMealsOut,
      schemaName: 'fridge_meals',
      maxTokens: 1800,
      timeoutMs: 30000,
      retries: 0,
      images: body.images,
      temperature: 0.4,
    },
    config,
  );
  logger.info('fridge.plan', { houseId: house.id, meals: data.meals.length });

  const difficultyRank = { easy: 0, medium: 1, hard: 2 } as const;
  const meals = [...data.meals]
    .sort(
      (a, b) =>
        a.time_minutes - b.time_minutes ||
        difficultyRank[a.difficulty] - difficultyRank[b.difficulty],
    )
    .map((meal, index) => ({
      rank: index + 1,
      title: meal.title,
      timeMinutes: meal.time_minutes,
      difficulty: meal.difficulty,
      ingredientsHave: meal.ingredients_have,
      ingredientsMissing: meal.ingredients_missing.map((i) => ({
        displayName: i.display_name,
        nameEn: i.name_en,
        quantity: i.quantity,
        unit: i.unit,
        aisleId: i.aisle_guess,
      })),
      steps: meal.steps,
    }));
  return c.json({ meals });
});
