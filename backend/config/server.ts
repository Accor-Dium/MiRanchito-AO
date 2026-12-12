import type { Core } from '@strapi/strapi';

const config = ({ env }: Core.Config.Shared.ConfigParams): Core.Config.Server => ({
  host: env('HOST', '0.0.0.0'),
  port: env.int('PORT', 1337),
  app: {
    keys: env.array('APP_KEYS')!,
  },
  // Detrás de Nginx con HTTPS (producción): PUBLIC_URL e IS_PROXIED se definen en el .env del servidor.
  url: env('PUBLIC_URL', ''),
  proxy: {
    koa: env.bool('IS_PROXIED', false),
    maxIpsCount: env.int('MAX_IPS_COUNT', 1),
  },
  webhooks: {
    populateRelations: env.bool('WEBHOOKS_POPULATE_RELATIONS', false),
  },
});

export default config;
