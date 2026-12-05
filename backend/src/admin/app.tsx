import type { StrapiApp } from '@strapi/strapi/admin';

export default {
  register(app: StrapiApp) {
    app.customFields.register({
      name: 'categoria',
      type: 'json',
      intlLabel: { id: 'categoria.label', defaultMessage: 'Categoría y subcategoría' },
      intlDescription: { id: 'categoria.description', defaultMessage: 'Selector dependiente de categorías' },
      components: {
        Input: async () => import('./CategoriaSelect') as never,
      },
    });
  },
};
