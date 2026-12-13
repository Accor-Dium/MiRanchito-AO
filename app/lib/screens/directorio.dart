import 'package:flutter/material.dart';
import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../encabezado.dart';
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
  final _busqueda = TextEditingController();

  @override
  void initState() {
    super.initState();
    _datos = _cargar();
    Api.cambios.addListener(_alCambiar);
  }

  @override
  void dispose() {
    Api.cambios.removeListener(_alCambiar);
    _busqueda.dispose();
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

  Widget _chip(String texto, bool activo, VoidCallback alTocar) =>
      FiltroOvalo(texto, activo: activo, alTocar: alTocar);

  List<Negocio> _lista(_Datos d) => d.negocios.where((n) => _coincide(n, d.cats)).toList();

  bool get _hayFiltros => _q.trim().isNotEmpty || _cat != null || _domicilio;

  void _limpiar() {
    _busqueda.clear();
    setState(() {
      _q = '';
      _cat = null;
      _sub = null;
      _domicilio = false;
    });
  }

  Widget _encabezado(_Datos? d) {
    final principales = d?.cats.where((c) => c.padreId == null).toList() ?? <Categoria>[];
    final subs = (d == null || _cat == null) ? <Categoria>[] : d.cats.where((c) => c.padreId == _cat!.id).toList();
    final total = d == null ? null : _lista(d).length;
    return EncabezadoAO(
      conteo: total == null ? null : (total == 1 ? '1 negocio' : '$total negocios'),
      buscador: Row(children: [
        Expanded(
          child: TextField(
            controller: _busqueda,
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(
              hintText: '🔍 Buscar negocio o categoría',
              filled: true,
              fillColor: AppColors.fondo,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borde),
              ),
            ),
          ),
        ),
        // Solo aparece cuando hay algo que limpiar: búsqueda, categoría o domicilio.
        if (_hayFiltros)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                onPressed: _limpiar,
                tooltip: 'Limpiar filtros',
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 22),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.tag,
                  foregroundColor: AppColors.tinta,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ),
      ]),
      filas: [
        if (d != null)
          FilaFiltros([
            _chip('🛵 Domicilio', _domicilio, () => setState(() => _domicilio = !_domicilio)),
            _chip('Todos', _cat == null, () => setState(() { _cat = null; _sub = null; })),
            for (final c in principales)
              _chip(c.etiqueta, _cat?.id == c.id, () => setState(() { _cat = c; _sub = null; })),
          ]),
        // Las subcategorías solo aparecen cuando la categoría elegida las tiene.
        if (subs.isNotEmpty)
          FilaFiltros([
            _chip('Todas', _sub == null, () => setState(() => _sub = null)),
            for (final s in subs) _chip(s.etiqueta, _sub?.id == s.id, () => setState(() => _sub = s)),
          ]),
      ],
    );
  }

  Widget _cuerpo(AsyncSnapshot<_Datos> snap) {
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
    final lista = _lista(snap.data!);
    if (lista.isEmpty) return const Center(child: Text('No encontramos negocios con esos filtros.'));
    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _datos = _refrescar());
        try {
          await _datos;
        } catch (_) {}
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        // Abajo se deja el lugar de la barra flotante.
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.paddingOf(context).bottom),
        itemCount: lista.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => NegocioCard(lista[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_Datos>(
        future: _datos,
        builder: (context, snap) => Column(children: [
          _encabezado(snap.data),
          Expanded(child: _cuerpo(snap)),
        ]),
      );
}
