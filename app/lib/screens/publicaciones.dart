import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'muro.dart';

class _Filtro<T> {
  final String etiqueta;
  final bool Function(T) ok;
  const _Filtro(this.etiqueta, this.ok);
}

class _Lista<T> extends StatefulWidget {
  final String titulo;
  final Future<List<T>> Function() cargar;
  final List<_Filtro<T>> filtros;
  final Widget Function(T) tarjeta;
  const _Lista(
      {required this.titulo,
      required this.cargar,
      required this.filtros,
      required this.tarjeta});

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
    Api.cambios.addListener(_alCambiar);
  }

  @override
  void dispose() {
    Api.cambios.removeListener(_alCambiar);
    super.dispose();
  }

  // Llegaron datos nuevos en segundo plano: se vuelven a leer sin perder la pestaña elegida.
  void _alCambiar() {
    if (mounted) setState(() => _f = widget.cargar());
  }

  Future<void> _recargar() async {
    setState(() => _f = Api.invalidar().then((_) => widget.cargar()));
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
                const Text('MI MUNICIPIO: AO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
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
                      child: FiltroOvalo(widget.filtros[i].etiqueta,
                          activo: _sel == i, alTocar: () => setState(() => _sel = i)),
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
              if (snap.connectionState != ConnectionState.done && !snap.hasData) return const Center(child: CircularProgressIndicator());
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
                        // Abajo se deja el lugar de la barra flotante.
                        padding: EdgeInsets.fromLTRB(0, 8, 0, 8 + MediaQuery.paddingOf(context).bottom),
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
        titulo: '🎉 Eventos',
        cargar: Api.noticias,
        filtros: [
          _Filtro<Noticia>('🏛️ Del Ayuntamiento', (n) => n.tipo == 'oficial'),
          _Filtro<Noticia>('🎉 De terceros', (n) => n.tipo != 'oficial'),
        ],
        tarjeta: Publicacion.evento,
      );
}

class AvisosScreen extends StatelessWidget {
  const AvisosScreen({super.key});

  @override
  Widget build(BuildContext context) => _Lista<Aviso>(
        titulo: '🔔 Avisos',
        cargar: Api.avisos,
        filtros: [
          _Filtro<Aviso>('Todos', (_) => true),
          _Filtro<Aviso>('🏛️ Ayuntamiento', (a) => a.emisor == 'ayuntamiento'),
          _Filtro<Aviso>('⛪ Parroquia', (a) => a.emisor != 'ayuntamiento'),
        ],
        tarjeta: Publicacion.aviso,
      );
}
