import type { Env, Vars } from './env';
import type { HouseDb } from './domain/types';

export type AppEnv = {
  Bindings: Env;
  Variables: Vars & {
    house: HouseDb;
  };
};

export function isDev(env: Env): boolean {
  return (
    env.ENVIRONMENT === 'development' ||
    env.ENVIRONMENT === 'test' ||
    env.ENVIRONMENT === 'local' ||
    !env.ENVIRONMENT
  );
}
