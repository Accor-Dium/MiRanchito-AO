import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

const _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String _fecha(DateTime? d) {
  if (d == null) return '';
  final l = d.toLocal();
  return '${l.day} ${_meses[l.month - 1]} ${l.year}';
}

String _unir(List<String?> partes) => partes.where((p) => p != null && p.isNotEmpty).join(' · ');

class _Filtro<T> {
  final String etiqueta;
  final bool Function(T) ok;
  const _Filtro(this.etiqueta, this.ok);
}

class _Tarjeta extends StatelessWidget {
  final Widget etiqueta;
  final String titulo;
  final String detalle;
  final String? imagen;
  final String? contenido;
  const _Tarjeta({required this.etiqueta, required this.titulo, required this.detalle, this.imagen, this.contenido});

  Widget _foto(double alto) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(imagen!,
            width: double.infinity, height: alto, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
      );

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                etiqueta,
                const SizedBox(height: 8),
                Text(titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
                if (imagen != null) ...[const SizedBox(height: 12), _foto(200)],
                if ((contenido ?? '').isNotEmpty) ...[const SizedBox(height: 12), Text(contenido!)],
              ]),
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.borde),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (imagen != null) ...[_foto(120), const SizedBox(height: 8)],
            etiqueta,
            const SizedBox(height: 6),
            Text(titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            if (detalle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
            ],
          ]),
        ),
      );
}

class _Lista<T> extends StatefulWidget {
  final String titulo;
  final Future<List<T>> Function() cargar;
  final List<_Filtro<T>> filtros;
  final Widget Function(T) tarjeta;
  const _Lista({required this.titulo, required this.cargar, required this.filtros, required this.tarjeta});

  @override
  State<_Lista<T>> createState() => _ListaState<T>();
}

class _ListaState<T> extends State<_Lista<T>> {
  late Future<List<T>> _f;
  int _sel = 0;

  @override
  void initState() {
    super.initState();
    _f = widget.cargar();
  }

  Future<void> _recargar() async {
    setState(() => _f = widget.cargar());
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: double.infinity,
          decoration: AppColors.encabezado,
          padding: EdgeInsets.fromLTRB(0, MediaQuery.of(context).padding.top + 12, 0, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ÁLVARO OBREGÓN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 2),
                Text(widget.titulo, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
              ]),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (var i = 0; i < widget.filtros.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(widget.filtros[i].etiqueta,
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13, color: _sel == i ? AppColors.blanco : AppColors.tinta)),
                        selected: _sel == i,
                        onSelected: (_) => setState(() => _sel = i),
                        selectedColor: AppColors.terracota,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.borde),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),
        Expanded(
          child: FutureBuilder<List<T>>(
            future: _f,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
              if (snap.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('No pudimos cargar las publicaciones. Revisa tu conexión.', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _recargar, child: const Text('Reintentar')),
                    ]),
                  ),
                );
              }
              final lista = snap.data!.where(widget.filtros[_sel].ok).toList();
              return RefreshIndicator(
                onRefresh: _recargar,
                child: lista.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No hay publicaciones por ahora.')),
                      ])
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: lista.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => widget.tarjeta(lista[i]),
                      ),
              );
            },
          ),
        ),
      ]);
}

class NoticiasScreen extends StatelessWidget {
  const NoticiasScreen({super.key});

  @override
  Widget build(BuildContext context) => _Lista<Noticia>(
        titulo: '📰 Noticias y eventos',
        cargar: Api.noticias,
        filtros: [
          _Filtro<Noticia>('🏛️ Oficial', (n) => n.tipo == 'oficial'),
          _Filtro<Noticia>('🎉 Eventos de terceros', (n) => n.tipo != 'oficial'),
        ],
        tarjeta: (n) => _Tarjeta(
          etiqueta: n.tipo == 'oficial'
              ? const Etiqueta('🏛️ Oficial', fondo: Color(0xFFDCE8F5))
              : const Etiqueta('🎉 Evento'),
          titulo: n.titulo,
          detalle: n.tipo == 'oficial'
              ? _unir([_fecha(n.publicadaEn), 'Ayuntamiento'])
              : _unir([_fecha(n.inicio ?? n.publicadaEn), n.lugar, n.organizador]),
          imagen: n.imagenUrl,
          contenido: (n.contenido ?? '').isNotEmpty ? n.contenido : n.resumen,
        ),
      );
}

class AvisosScreen extends StatelessWidget {
  const AvisosScreen({super.key});

  Widget _etiqueta(String tipo) => switch (tipo) {
        'horario' => const Etiqueta('⛪ Horario de misa', fondo: AppColors.grisClaro),
        'boda' => const Etiqueta('💍 Boda'),
        'defuncion' => const Etiqueta('🕯️ Defunción', fondo: AppColors.grisClaro),
        _ => const Etiqueta('📢 Comunicado', fondo: Color(0xFFDCE8F5)),
      };

  @override
  Widget build(BuildContext context) => _Lista<Aviso>(
        titulo: '🔔 Avisos parroquiales',
        cargar: Api.avisos,
        filtros: [
          _Filtro<Aviso>('Todos', (_) => true),
          _Filtro<Aviso>('⛪ Misas', (a) => a.tipo == 'horario'),
          _Filtro<Aviso>('💍 Bodas', (a) => a.tipo == 'boda'),
          _Filtro<Aviso>('🕯️ Defunciones', (a) => a.tipo == 'defuncion'),
          _Filtro<Aviso>('📢 Comunicados', (a) => a.tipo == 'comunicado'),
        ],
        tarjeta: (a) => _Tarjeta(
          etiqueta: _etiqueta(a.tipo),
          titulo: a.titulo,
          detalle: _unir([_fecha(a.fecha ?? a.publicadoEn), a.lugar]),
          imagen: a.imagenUrl,
          contenido: a.contenido,
        ),
      );
}
