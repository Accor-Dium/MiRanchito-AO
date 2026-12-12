import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../acciones.dart';
import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class FichaScreen extends StatefulWidget {
  final Negocio negocio;
  const FichaScreen({super.key, required this.negocio});
  @override
  State<FichaScreen> createState() => _FichaState();
}

class _FichaState extends State<FichaScreen> {
  @override
  void initState() {
    super.initState();
    Api.metrica('negocio', widget.negocio.id, 'vista');
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.negocio;
    return Scaffold(
      body: Column(children: [
        Container(
          width: double.infinity,
          decoration: AppColors.encabezado,
          padding: EdgeInsets.fromLTRB(8, MediaQuery.of(context).padding.top + 4, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: AppColors.tinta),
              child: const Text('← Volver', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('🏪 ${n.nombre}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  Etiqueta(n.principal?.nombre ?? 'Sin categoría'),
                  if (n.servicioDomicilio) const Etiqueta('🛵 A domicilio', verde: true),
                ]),
              ]),
            ),
          ]),
        ),
        Expanded(
          // El margen de abajo suma la barra de gestos del sistema, para que los botones no queden debajo.
          child: ListView(padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewPaddingOf(context).bottom), children: [
            _Resumen(n),
            if ((n.descripcion ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(n.descripcion!, style: const TextStyle(color: AppColors.gris)),
            ],
            if (n.tieneUbicacion) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 170,
                  child: FlutterMap(
                    options: MapOptions(initialCenter: LatLng(n.latitud!, n.longitud!), initialZoom: 16),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: userAgentMapa,
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: LatLng(n.latitud!, n.longitud!),
                          width: 40,
                          height: 40,
                          child: const Text('📍', style: TextStyle(fontSize: 30)),
                        ),
                      ]),
                      const RichAttributionWidget(attributions: [TextSourceAttribution('© OpenStreetMap contributors')]),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            BotonesContacto(n),
            if (n.tieneUbicacion) ...[
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => comoLlegar(n),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.tag,
                  foregroundColor: AppColors.primario,
                  minimumSize: const Size.fromHeight(44),
                ),
                child: const Text('🧭 Cómo llegar'),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Imagen del negocio a la izquierda y datos clave a la derecha.
class _Resumen extends StatelessWidget {
  final Negocio n;
  const _Resumen(this.n);

  Widget _sinImagen() => const Center(child: Text('🏪', style: TextStyle(fontSize: 48)));

  // Primera foto; si no hay, el logo (completo, sin recortar); si no, un icono.
  // Debajo va la misma imagen que ya se vio en la tarjeta (sigue en memoria), y encima la
  // versión más grande entra con un desvanecido: así no hay un salto de "vacío" a foto.
  Widget _imagen(BuildContext context) {
    final grande = n.fotoUrl ?? n.logoUrl;
    if (grande == null) return _sinImagen();
    final chica = n.fotoMiniUrl ?? n.logoUrl;
    final px = (ImagenNegocio.lado * MediaQuery.devicePixelRatioOf(context)).round();
    final ajuste = n.fotoUrl != null ? BoxFit.cover : BoxFit.contain;
    return Stack(fit: StackFit.expand, children: [
      if (chica != null)
        Image.network(chica, cacheWidth: px, fit: ajuste, errorBuilder: (_, _, _) => const SizedBox.shrink()),
      Image.network(
        grande,
        fit: ajuste,
        frameBuilder: (_, imagen, cuadro, inmediata) => inmediata
            ? imagen
            : AnimatedOpacity(opacity: cuadro == null ? 0 : 1, duration: const Duration(milliseconds: 250), child: imagen),
        errorBuilder: (_, _, _) => chica == null ? _sinImagen() : const SizedBox.shrink(),
      ),
    ]);
  }

  Widget _dato(String icono, String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(icono),
          const SizedBox(width: 6),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ]),
      );

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: AppColors.borde),
          borderRadius: BorderRadius.circular(14),
        ),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: Stack(children: [
                Positioned.fill(child: _imagen(context)),
              ]),
            ),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 190),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if ((n.direccion ?? '').isNotEmpty) _dato('📍', n.direccion!),
                    if ((n.horario ?? '').isNotEmpty) _dato('🕒', n.horario!),
                    if ((n.telefono ?? '').isNotEmpty) _dato('📞', n.telefono!),
                    _dato('🛵', 'A domicilio: ${n.servicioDomicilio ? 'Sí' : 'No'}'),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
}
