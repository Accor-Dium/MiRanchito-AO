import { factories } from '@strapi/strapi';

const UID = 'api::aviso-parroquial.aviso-parroquial';

// Público: avisos del Ayuntamiento y, de la parroquia, solo los que esta autorizó.
const VISIBLES = { $or: [{ emisor: 'ayuntamiento' }, { autorizadoParroquia: true }] };

export default factories.createCoreController(UID, ({ strapi }) => ({
  async find(ctx) {
    const filtros = ctx.query.filters;
    ctx.query = { ...ctx.query, filters: { $and: filtros ? [filtros, VISIBLES] : [VISIBLES] } } as typeof ctx.query;
    return super.find(ctx);
  },

  async findOne(ctx) {
    const visible = await strapi.documents(UID).findFirst({
      status: 'published',
      filters: { $and: [{ documentId: ctx.params.id }, VISIBLES] } as never,
    });
    if (!visible) return ctx.notFound();
    return super.findOne(ctx);
  },
}));
