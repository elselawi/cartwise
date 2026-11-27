import type { HouseRoom } from './do/HouseRoom';

export interface Env {
  DB: D1Database;
  CACHE: KVNamespace;
  MEDIA: R2Bucket;
  HOUSE_ROOM: DurableObjectNamespace<HouseRoom>;
  ENRICH_Q: Queue<EnrichMessage>;
  PHOTO_Q: Queue<PhotoMessage>;
  IMAGES?: ImagesBinding;
  EMAIL?: SendEmail;
  METRICS?: AnalyticsEngineDataset;
  ASSETS: Fetcher;
  RL_GENERAL?: RateLimit;
  RL_AUTH?: RateLimit;
  RL_AI?: RateLimit;
  RL_JOIN?: RateLimit;

  KEY_ENC_SECRET: string;
  KEY_ENC_SECRET_PREV?: string;
  JOIN_PEPPER: string;
  SERVICE_OPENROUTER_KEY?: string;
  RESEND_API_KEY?: string;
  GOOGLE_CLIENT_ID?: string;
  GOOGLE_CLIENT_SECRET?: string;

  PUBLIC_ORIGIN: string;
  EMAIL_FROM: string;
  APP_MIN_VERSION: string;
  MAILER: string;
  ENVIRONMENT?: string;
  /** Test-only override for scrypt cost. Never set in production. */
  SCRYPT_N?: string;
}

export interface EnrichMessage {
  kind: 'enrich';
  houseId: string;
  itemId: string;
  reason?: 'create' | 'reenrich' | 'retry' | 'location' | 'key';
}

export interface PhotoMessage {
  kind: 'photo';
  canonicalKey: string;
  houseId?: string;
}

export type QueueMessage = EnrichMessage | PhotoMessage;

export interface Vars {
  requestId: string;
  userId: string;
  sessionId: string;
  userEmail: string;
  userLocale: string;
  houseId: string;
  role: 'owner' | 'member';
}
