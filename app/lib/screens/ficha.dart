import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../acciones.dart';
import '../api.dart';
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
          color: AppColors.crema,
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
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.borde),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if ((n.descripcion ?? '').isNotEmpty)
                  Text(n.descripcion!, style: const TextStyle(color: AppColors.gris)),
                if ((n.direccion ?? '').isNotEmpty) ...[const SizedBox(height: 8), Text('📍 ${n.direccion}')],
                if ((n.horario ?? '').isNotEmpty) ...[const SizedBox(height: 8), Text('🕒 ${n.horario}')],
                const SizedBox(height: 8),
                Text('🛵 Servicio a domicilio: ${n.servicioDomicilio ? 'Sí' : 'No'}'),
              ]),
            ),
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
                        userAgentPackageName: 'com.example.app', // cambia por tu applicationId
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
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                child: const Text('🧭 Cómo llegar'),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
