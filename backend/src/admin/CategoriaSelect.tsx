import { useEffect, useState } from 'react';
import { Box, Field, Flex, SingleSelect, SingleSelectOption } from '@strapi/design-system';
import { useField } from '@strapi/strapi/admin';

type Categoria = { documentId: string; nombre: string; icono: string | null; padre: { documentId: string } | null };
type Valor = { categoria: string | null; subcategoria: string | null };

const VACIO: Valor = { categoria: null, subcategoria: null };

function leer(v: unknown): Valor {
  try {
    const o = typeof v === 'string' ? JSON.parse(v) : v;
    return { ...VACIO, ...(o as Partial<Valor> | null) };
  } catch {
    return VACIO;
  }
}

export default function CategoriaSelect({ name, disabled }: { name: string; disabled?: boolean }) {
  const field = useField(name);
  const [cats, setCats] = useState<Categoria[]>([]);
  const [fallo, setFallo] = useState(false);

  useEffect(() => {
    // Usa la lectura pública de categorías que abre src/index.ts
    fetch('/api/categorias?populate=padre&pagination[pageSize]=100&sort=orden')
      .then((r) => (r.ok ? r.json() : Promise.reject(r.status)))
      .then((j) => setCats(j.data))
      .catch(() => setFallo(true));
  }, []);

  const valor = leer(field.value);
  const guardar = (v: Valor) => field.onChange(name, JSON.stringify(v));
  const principales = cats.filter((c) => !c.padre);
  const hijas = cats.filter((c) => c.padre && c.padre.documentId === valor.categoria);

  const error = fallo ? 'No se pudieron cargar las categorías.' : field.error;

  return (
    <Flex alignItems="flex-start" gap={4}>
      <Box flex="1">
      <Field.Root name={name} error={error}>
        <Field.Label>categoriaPrincipal</Field.Label>
        <SingleSelect
          placeholder="Elige una categoría"
          disabled={disabled}
          value={valor.categoria ?? ''}
          onChange={(v) => guardar({ categoria: String(v), subcategoria: null })}
        >
          {principales.map((c) => (
            <SingleSelectOption key={c.documentId} value={c.documentId}>
              {c.icono ? `${c.icono} ${c.nombre}` : c.nombre}
            </SingleSelectOption>
          ))}
        </SingleSelect>
        <Field.Error />
      </Field.Root>
      </Box>
      <Box flex="1">
      <Field.Root name={`${name}-sub`}>
        <Field.Label>categoriaSecundaria</Field.Label>
        <SingleSelect
          placeholder={
            !valor.categoria ? 'Primero elige una categoría' : hijas.length ? 'Elige una subcategoría' : 'Sin subcategorías'
          }
          disabled={disabled || hijas.length === 0}
          value={valor.subcategoria ?? ''}
          onChange={(v) => guardar({ ...valor, subcategoria: String(v) })}
        >
          {hijas.map((c) => (
            <SingleSelectOption key={c.documentId} value={c.documentId}>
              {c.nombre}
            </SingleSelectOption>
          ))}
        </SingleSelect>
      </Field.Root>
      </Box>
    </Flex>
  );
}
