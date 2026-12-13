import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../acciones.dart';
import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'ficha.dart';

/// Centro aproximado del municipio, para cuando no hay pines que mostrar.
const _centro = LatLng(19.8167, -101.0333);

class _Datos {
  final List<Categoria> cats;
  final List<Negocio> negocios; // solo los que tienen ubicación válida
  _Datos(this.cats, this.negocios);
}

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});
  @override
  State<MapaScreen> createState() => _MapaState();
}

class _MapaState extends State<MapaScreen> {
  late Future<_Datos> _datos;
  Categoria? _cat;
  Negocio? _elegido;

  @override
  void initState() {
    super.initState();
    _datos = _cargar();
    Api.cambios.addListener(_alCambiar);
  }

  @override
  void dispose() {
    Api.cambios.removeListener(_alCambiar);
    super.dispose();
  }

  // Llegaron datos nuevos en segundo plano: se vuelven a leer sin perder el filtro ni el pin elegido.
  void _alCambiar() {
    if (mounted) setState(() => _datos = _cargar());
  }

  Future<_Datos> _cargar() async {
    final r = await Future.wait([Api.categorias(), Api.negocios()]);
    return _Datos(r[0] as List<Categoria>, (r[1] as List<Negocio>).where((n) => n.tieneUbicacion).toList());
  }

  Future<_Datos> _refrescar() async {
    await Api.invalidar();
    return _cargar();
  }

  void _recargar() => setState(() {
        _elegido = null;
        _cat = null;
        _datos = _refrescar();
      });

  bool _enCategoria(Negocio n, Categoria c, List<Categoria> cats) {
    final ids = {c.id, ...cats.where((s) => s.padreId == c.id).map((s) => s.id)};
    return ids.contains(n.principal?.id) || ids.contains(n.secundaria?.id);
  }

  LatLng _punto(Negocio n) => LatLng(n.latitud!, n.longitud!);

  Widget _encabezado() => Container(
        width: double.infinity,
        decoration: AppColors.encabezado,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 8, 10),
        child: Row(children: [
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MI MUNICIPIO: AO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
              SizedBox(height: 2),
              Text('📍 Mapa', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            ]),
          ),
          IconButton(onPressed: _recargar, tooltip: 'Actualizar', icon: const Icon(Icons.refresh)),
        ]),
      );

  Widget _filtros(_Datos d) {
    // Solo categorías que tienen al menos un negocio en el mapa.
    final principales =
        d.cats.where((c) => c.padreId == null && d.negocios.any((n) => _enCategoria(n, c, d.cats))).toList();
    final chips = [
      FiltroOvalo('Todos', activo: _cat == null, alTocar: () => setState(() { _cat = null; _elegido = null; })),
      for (final c in principales)
        FiltroOvalo(c.etiqueta, activo: _cat?.id == c.id, alTocar: () => setState(() { _cat = c; _elegido = null; })),
    ];
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)],
      ),
    );
  }

  Marker _pin(Negocio n) {
    final activo = _elegido?.id == n.id;
    return Marker(
      point: _punto(n),
      width: 56,
      height: 56,
      alignment: Alignment.topCenter, // la punta del pin queda sobre el lugar
      child: Semantics(
        button: true,
        label: n.nombre,
        child: GestureDetector(
          onTap: () {
            setState(() => _elegido = n);
            Api.metrica('negocio', n.id, 'mapa');
          },
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Icon(Icons.location_on, size: activo ? 56 : 42, color: activo ? AppColors.acento : AppColors.primario),
          ),
        ),
      ),
    );
  }

  Widget _tarjeta(Negocio n) {
    final detalle = [n.principal?.nombre, n.horario].where((t) => t != null && t.isNotEmpty).join(' · ');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blanco,
        border: Border.all(color: AppColors.borde),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(n.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        if (detalle.isNotEmpty) Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
        const SizedBox(height: 10),
        Row(children: [
          if ((n.telefono ?? '').trim().isNotEmpty) ...[
            Expanded(child: FilledButton(onPressed: () => llamar(n), child: const Text('📞 Llamar'))),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FichaScreen(negocio: n))),
              child: const Text('Ver ficha'),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _contenido(_Datos d) {
    final lista = _cat == null ? d.negocios : d.negocios.where((n) => _enCategoria(n, _cat!, d.cats)).toList();
    // El pin elegido se dibuja al final para que quede encima.
    final orden = [...lista.where((n) => n.id != _elegido?.id), ...lista.where((n) => n.id == _elegido?.id)];
    return Column(children: [
      _filtros(d),
      Expanded(
        child: Stack(children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: _centro,
              initialZoom: 14,
              initialCameraFit: d.negocios.isEmpty
                  ? null
                  : CameraFit.coordinates(
                      coordinates: d.negocios.map(_punto).toList(),
                      padding: const EdgeInsets.all(60),
                      maxZoom: 16,
                    ),
              onTap: (_, _) => setState(() => _elegido = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: userAgentMapa,
              ),
              MarkerLayer(markers: orden.map(_pin).toList()),
              // La barra flotante queda encima del mapa: la atribución y la tarjeta se suben para no taparse.
              Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                child: const RichAttributionWidget(
                  alignment: AttributionAlignment.bottomLeft,
                  attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
                ),
              ),
            ],
          ),
          if (d.negocios.isEmpty)
            const Align(
              alignment: Alignment.topCenter,
              child: Card(
                margin: EdgeInsets.all(12),
                child: Padding(padding: EdgeInsets.all(12), child: Text('Aún no hay negocios con ubicación.')),
              ),
            ),
          if (_elegido != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                child: _tarjeta(_elegido!),
              ),
            ),
        ]),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        _encabezado(),
        Expanded(
          child: FutureBuilder<_Datos>(
            future: _datos,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done && !snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('No pudimos cargar el mapa. Revisa tu conexión.', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _recargar, child: const Text('Reintentar')),
                    ]),
                  ),
                );
              }
              return _contenido(snap.data!);
            },
          ),
        ),
      ]);
}
