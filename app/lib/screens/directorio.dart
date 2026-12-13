import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class _Datos {
  final List<Categoria> cats;
  final List<Negocio> negocios;
  _Datos(this.cats, this.negocios);
}

class DirectorioScreen extends StatefulWidget {
  const DirectorioScreen({super.key});
  @override
  State<DirectorioScreen> createState() => _DirectorioState();
}

class _DirectorioState extends State<DirectorioScreen> {
  late Future<_Datos> _datos;
  String _q = '';
  Categoria? _cat;
  Categoria? _sub;
  bool _domicilio = false;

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

  // Llegaron datos nuevos en segundo plano: se vuelven a leer sin tocar filtros ni búsqueda.
  void _alCambiar() {
    if (mounted) setState(() => _datos = _cargar());
  }

  Future<_Datos> _cargar() async {
    final r = await Future.wait([Api.categorias(), Api.negocios()]);
    return _Datos(r[0] as List<Categoria>, r[1] as List<Negocio>);
  }

  Future<_Datos> _refrescar() async {
    await Api.invalidar();
    return _cargar();
  }

  bool _coincide(Negocio n, List<Categoria> cats) {
    if (_domicilio && !n.servicioDomicilio) return false;
    final ids = <String>{};
    if (_sub != null) {
      ids.add(_sub!.id);
    } else if (_cat != null) {
      ids.add(_cat!.id);
      ids.addAll(cats.where((c) => c.padreId == _cat!.id).map((c) => c.id));
    }
    if (ids.isNotEmpty && !(ids.contains(n.principal?.id) || ids.contains(n.secundaria?.id))) return false;
    final q = _q.trim().toLowerCase();
    if (q.isEmpty) return true;
    final texto = [n.nombre, n.descripcion, n.principal?.nombre, n.secundaria?.nombre]
        .whereType<String>()
        .join(' ')
        .toLowerCase();
    return texto.contains(q);
  }

  Widget _fila(List<Widget> chips) => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)],
        ),
      );

  Widget _chip(String texto, bool activo, VoidCallback alTocar) =>
      FiltroOvalo(texto, activo: activo, alTocar: alTocar);

  Widget _encabezado() => Container(
        decoration: AppColors.encabezado,
        padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('MI MUNICIPIO: AO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 2),
          const Text('📒 Directorio', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: '🔍 Buscar negocio o categoría',
              filled: true,
              fillColor: AppColors.fondo,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borde),
              ),
            ),
          ),
        ]),
      );

  Widget _contenido(_Datos d) {
    final principales = d.cats.where((c) => c.padreId == null).toList();
    final subs = _cat == null ? <Categoria>[] : d.cats.where((c) => c.padreId == _cat!.id).toList();
    final lista = d.negocios.where((n) => _coincide(n, d.cats)).toList();
    return Column(children: [
      const SizedBox(height: 8),
      _fila([
        _chip('Todos', _cat == null, () => setState(() { _cat = null; _sub = null; })),
        for (final c in principales)
          _chip(c.etiqueta, _cat?.id == c.id, () => setState(() { _cat = c; _sub = null; })),
      ]),
      _fila([
        _chip('🛵 A domicilio', _domicilio, () => setState(() => _domicilio = !_domicilio)),
        if (_cat != null) _chip('Todas', _sub == null, () => setState(() => _sub = null)),
        for (final s in subs) _chip(s.etiqueta, _sub?.id == s.id, () => setState(() => _sub = s)),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Mostrando ${lista.length} negocios', style: const TextStyle(fontSize: 12, color: AppColors.gris)),
        ),
      ),
      Expanded(
        child: lista.isEmpty
            ? const Center(child: Text('No encontramos negocios con esos filtros.'))
            : RefreshIndicator(
                onRefresh: () async {
                  setState(() => _datos = _refrescar());
                  try {
                    await _datos;
                  } catch (_) {}
                },
                child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                // Abajo se deja el lugar de la barra flotante.
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
                itemCount: lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => NegocioCard(lista[i]),
              )),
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
                      const Text('No pudimos cargar el directorio. Revisa tu conexión.', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: () => setState(() => _datos = _refrescar()), child: const Text('Reintentar')),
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
