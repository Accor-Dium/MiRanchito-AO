# CLAUDE.md — MiRanchito-AO

App municipal de Álvaro Obregón: directorio de negocios, noticias y eventos, y avisos parroquiales.
Etapa temprana (MVP). Datos de este archivo revisados el 2026-12-03.

## Arquitectura

    App Flutter (app/) --HTTP/JSON--> Strapi 5 (backend/) --> SQLite (backend/.tmp/data.db)
      + mapa con OpenStreetMap; enlaces a teléfono, WhatsApp y Google Maps

## Comandos

- Backend: `cd backend && npm run develop` (puerto 1337). Otros: `npm run build`, `npm run start`.
- App en emulador Android: `cd app && flutter run` (usa `http://10.0.2.2:1337`).
- App en teléfono real: `flutter run --dart-define=API_BASE=http://IP-DE-TU-PC:1337`
- Análisis y pruebas: `flutter analyze`, `flutter test`
- Tipos del backend: `cd backend && npx tsc --noEmit`

## App Flutter

- Dart `>=3.13.3 <4.0.0`, Flutter `>=3.44.0` (stable), versión `1.0.0+1`
- Paquetes (instalados): http 1.6.0, url_launcher 6.3.3, flutter_map 8.3.2, latlong2 0.10.1,
  google_fonts 8.2.1 (fija), cupertino_icons 1.0.9, flutter_lints 6.0.0
- Android: Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0, Java 17. SDKs heredados de Flutter. Existe también `web/`.
- Estado con `setState` + `FutureBuilder` (sin Provider/Riverpod/Bloc)

Archivos en `app/lib/`:
- `main.dart`: arranque y navegación (Directorio, Noticias, Avisos, Mapa; `screens/mapa.dart`: pines por categoría y tarjeta con Llamar / Ver ficha; `tieneUbicacion` solo acepta coordenadas dentro de México). `api.dart` guarda las listas en el teléfono (shared_preferences) y las reutiliza (15 min el directorio y el mapa, 2 min eventos y avisos); jalar para actualizar o Reintentar llama `Api.invalidar()`; si la copia ya venció se muestra de inmediato y se renueva en segundo plano (`Api.cambios` avisa a las pantallas si algo cambió); sin conexión se queda con la copia. Las imágenes usan Image.network: con cached_network_image se ponían negras o caían al emoji al volver de una ficha, así que se descartó
- Responsividad: en `main.dart` el `builder` de MaterialApp limita el contenido a 720 dp de ancho (`anchoMaximo`) y la letra del sistema a 1.3x (`escalaMaxima`); en celulares (lado corto < 600 dp) la app queda vertical y en tabletas gira libre. Los márgenes inferiores de pantallas sin barra de navegación suman `MediaQuery.viewPaddingOf(context).bottom`. `test/responsivo_test.dart` revisa que tarjetas, eventos y avisos no se desborden de 320 a 800 dp con letra normal y grande. La navegación es `BarraFlotante` (`lib/barra_flotante.dart`, cápsula blanca sin desenfoque, pestaña activa con nombre) puesta en `bottomNavigationBar` con `extendBody: true`: el contenido llega hasta abajo, por eso las listas del directorio, eventos y avisos suman `MediaQuery.paddingOf(context).bottom`, y en el mapa se suben la atribución y la tarjeta; con el teclado abierto la barra se esconde (`test/barra_test.dart`). Las cuatro pestañas comparten el encabezado compacto `EncabezadoAO` + `FilaFiltros` (`lib/encabezado.dart`): nombre de la app con conteo o acción a la derecha, buscador solo en el directorio y filtros dentro del encabezado blanco, sin título grande (la barra de abajo ya dice la pestaña); en el directorio las subcategorías aparecen en una segunda fila solo si la categoría las tiene y el botón de limpiar filtros solo si hay algo que limpiar (`test/encabezado_test.dart`)
- `config.dart`: `API_BASE` y `urlAbsoluta`
- `api.dart`: peticiones REST (timeout de 15 s en consultas) y envío de métricas
- `models.dart`: Categoria, Negocio, Noticia, Aviso (id = `documentId`)
- `acciones.dart`: llamar, WhatsApp (prefijo 52 a números de 10 dígitos), cómo llegar
- `theme.dart` (paleta blanco, verde del logo (primario) y naranja de acento en AppColors, Nunito; sin Noto Color Emoji
  porque congelaba la carga en Chrome), `widgets.dart` (componentes compartidos;
  la tarjeta del directorio usa imagen de 96 px y etiquetas de categoría y subcategoría)
- La ficha muestra imagen a la izquierda y datos a la derecha (primera foto, si no el logo)
- `screens/`: `directorio.dart`, `ficha.dart`, `publicaciones.dart` (noticias y avisos)

## Backend Strapi

- Node `>=22.0.0 <=26.x.x`, TypeScript 5.9.3
- @strapi/strapi, database, plugin-users-permissions y plugin-cloud 5.64.0; better-sqlite3 12.11.1
- react y react-dom 18.3.1, react-router-dom 6.30.6, styled-components 6.7.0
- @types/node 22.20.7, @types/react 18.3.32, @types/react-dom 18.3.7
- Internas de Strapi: koa 2.16.4, knex 3.3.0, vite 6.4.5
- `config/database.ts` admite sqlite (por defecto), mysql y postgres
- REST: límite por defecto 25, máximo 100, `strictParams` activo

Tipos de contenido (`backend/src/api/`):
- `categoria`: jerárquica (padre/hijas), icono, orden. Sin borrador.
- `negocio`: contacto, ubicación, logo, fotos, enlace, consentimiento (estado, fecha, folio). Con borrador.
- `noticia`: tipo oficial/tercero, datos de evento, fechaCaducidad. Con borrador.
- `aviso-parroquial`: tipo horario/boda/defuncion/comunicado, fechaCaducidad, autorizadoParroquia. Con borrador.
- `metrica-diaria`: fecha, entidad, entidadId, tipo, conteo. Sin borrador.

Controladores, rutas y servicios son los genéricos de Strapi. `src/index.ts` abre lectura pública
(find/findOne) de negocio, categoria, noticia y aviso-parroquial, y carga 15 categorías principales
con 56 subcategorías si no hay ninguna.

- `screens/carga.dart`: pantalla de carga de 3 s; muestra `app/assets/logo.png` si existe
- `screens/muro.dart`: muro de Eventos y Avisos (imagen completa con zoom, Ver más, Compartir por
  WhatsApp y Agendar en Google Calendar); `screens/fechas.dart`: formato de fechas
- La pestaña Eventos usa el tipo `noticia`. Avisos usa `aviso-parroquial` (nombre visible "Aviso"),
  con `emisor` parroquia/ayuntamiento y filtros Todos, Ayuntamiento y Parroquia (interfaz sencilla a propósito).
  El controlador solo entrega avisos del Ayuntamiento o con `autorizadoParroquia`

Selector de categorías: el campo `clasificacion` (custom field `global::categoria`,
`src/admin/CategoriaSelect.tsx`) ocupa en el formulario el lugar de categoriaPrincipal (padre) y
categoriaSecundaria (subcategoría). `src/clasificacion.ts` valida y copia la selección a esas relaciones.

Rol "Capturista": se crea a mano en el panel (ver README.md).

## Pendientes conocidos

- [ ] No existe la ruta `/api/metricas/registrar` que usa la app; el error se ignora
- [ ] La API no filtra por `consentimientoEstado`; los campos de consentimiento no son privados
- [ ] Valores de plantilla: `com.example.app`, nombre `app`, firma release con llaves debug, README de Flutter
- [ ] Sin paginación (máx. 100 negocios y categorías, 50 noticias y avisos)
- [ ] README.md dice 14 categorías; el código carga 15
- [ ] Producción: HTTPS y base de datos como PostgreSQL

## Reglas de seguridad

- Nunca subir `.env`, tokens ni documentos de consentimiento.
- El consentimiento se guarda como folio de referencia; el archivo vive fuera del repo.

## Publicar una versión nueva (aviso de actualización)
La app consulta al abrir el último Release de GitHub (`app/lib/actualizacion.dart`, una vez por arranque, falla en silencio) y, si su etiqueta es mayor que la versión instalada, ofrece descargar el APK.
1. Subir `version:` en `app/pubspec.yaml` (ej. `1.0.1+2`; lo que cuenta para el aviso es la parte antes del `+`).
2. `flutter build apk --release --dart-define=API_BASE=https://TU-DOMINIO`.
3. En GitHub: Releases > Draft a new release, etiqueta `v1.0.1` (igual a la versión), adjuntar el `app-release.apk`, publicar (no como borrador ni pre-release).
4. El APK debe ir firmado siempre con la misma llave; si cambia la firma, Android no deja actualizar encima. Pendiente: llave de release propia (ahora se firma con la de depuración).

