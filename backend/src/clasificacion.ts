import type { Core } from '@strapi/strapi';
import { errors } from '@strapi/utils';

/**
 * El campo «clasificacion» del panel guarda { categoria, subcategoria }.
 * Aquí se valida y se copia a las relaciones que consume la app:
 * categoriaPrincipal (padre) y categoriaSecundaria (subcategoría).
 */
export function registrarClasificacion(strapi: Core.Strapi) {
  strapi.customFields.register({ name: 'categoria', type: 'json' });

  strapi.documents.use(async (context, next) => {
    if (context.uid !== 'api::negocio.negocio' || !['create', 'update'].includes(context.action)) return next();

    const data = (context.params as { data?: Record<string, unknown> }).data;
    const crudo = data?.clasificacion;
    if (!data || !crudo) return next();

    const valor = (typeof crudo === 'string' ? JSON.parse(crudo) : crudo) as {
      categoria?: string | null;
      subcategoria?: string | null;
    };
    const buscar = (documentId: string) =>
      strapi.documents('api::categoria.categoria').findOne({ documentId, populate: ['padre'] });

    if (valor.categoria) {
      const categoria = await buscar(valor.categoria);
      if (!categoria || categoria.padre) throw new errors.ValidationError('La categoría elegida no es válida.');
    }
    if (valor.subcategoria) {
      const sub = await buscar(valor.subcategoria);
      if (!valor.categoria || sub?.padre?.documentId !== valor.categoria) {
        throw new errors.ValidationError('La subcategoría no pertenece a la categoría elegida.');
      }
    }

    data.clasificacion = valor;
    data.categoriaPrincipal = { set: valor.categoria ? [valor.categoria] : [] };
    data.categoriaSecundaria = { set: valor.subcategoria ? [valor.subcategoria] : [] };
    return next();
  });
}

const NEGOCIO = 'api::negocio.negocio';

/** Pone el selector dependiente en el lugar de los dos campos de relación del formulario. */
export async function ubicarSelector(strapi: Core.Strapi) {
  const servicio = strapi.plugin('content-manager').service('content-types');
  const config = await servicio.findConfiguration({ uid: NEGOCIO });
  const originales = ['categoriaPrincipal', 'categoriaSecundaria'];
  const filas: { name: string; size: number }[][] = config.layouts.edit;
  const posicion = filas.findIndex((f) => f.some((c) => originales.includes(c.name)));
  if (posicion === -1) return;

  const quitar = [...originales, 'clasificacion'];
  const edit = filas.map((f) => f.filter((c) => !quitar.includes(c.name)));
  edit.splice(posicion, 0, [{ name: 'clasificacion', size: 12 }]);
  const { uid, ...resto } = config;
  await servicio.updateConfiguration(
    { uid: NEGOCIO },
    { ...resto, layouts: { ...config.layouts, edit: edit.filter((f) => f.length > 0) } }
  );
}

/** Llena el selector de los negocios que ya tenían categorías asignadas. */
export async function copiarCategoriasExistentes(strapi: Core.Strapi) {
  const negocios = await strapi.db.query(NEGOCIO).findMany({
    populate: { categoriaPrincipal: { populate: ['padre'] }, categoriaSecundaria: { populate: ['padre'] } },
    orderBy: { id: 'asc' },
  });
  for (const n of negocios) {
    const principal = n.categoriaPrincipal;
    if (n.clasificacion || !principal || principal.padre) continue;
    const sub = n.categoriaSecundaria;
    if (sub && sub.padre?.documentId !== principal.documentId) continue;
    await strapi.db.query(NEGOCIO).update({
      where: { id: n.id },
      data: { clasificacion: { categoria: principal.documentId, subcategoria: sub?.documentId ?? null } },
    });
  }
}
