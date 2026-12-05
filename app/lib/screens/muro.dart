import 'package:flutter/material.dart';
import '../acciones.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'fechas.dart';

/// Publicación del muro de noticias y eventos.
class PublicacionMuro extends StatefulWidget {
  final Noticia n;
  const PublicacionMuro(this.n, {super.key});

  @override
  State<PublicacionMuro> createState() => _PublicacionState();
}

class _PublicacionState extends State<PublicacionMuro> {
  bool _abierta = false;

  Noticia get n => widget.n;
  bool get _oficial => n.tipo == 'oficial';

  Widget _encabezado() {
    final organizador = (n.organizador ?? '').isNotEmpty ? n.organizador! : 'Organizador';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        CircleAvatar(backgroundColor: AppColors.tag, child: Text(_oficial ? '🏛️' : '🎉')),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_oficial ? 'Ayuntamiento' : organizador, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(unir([fecha(n.publicadaEn), _oficial ? 'Oficial' : 'Evento']),
                style: const TextStyle(fontSize: 12, color: AppColors.gris)),
          ]),
        ),
      ]),
    );
  }

  // La imagen se muestra entera; si es muy alta, se limita y quedan márgenes a los lados.
  Widget _imagen(String url) => GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ImagenCompleta(url))),
        child: Container(
          width: double.infinity,
          color: AppColors.tag,
          constraints: const BoxConstraints(maxHeight: 480),
          child: Image.network(
            url,
            width: double.infinity,
            fit: BoxFit.contain,
            frameBuilder: (_, imagen, cuadro, inmediata) => inmediata || cuadro != null
                ? imagen
                : const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            errorBuilder: (_, _, _) =>
                const SizedBox(height: 80, child: Center(child: Text('No se pudo cargar la imagen'))),
          ),
        ),
      );

  Widget _datosEvento(DateTime inicio) {
    final l = inicio.toLocal();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(children: [
        Container(
          width: 52,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borde),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: [
            Text(meses[l.month - 1].toUpperCase(),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.terracota)),
            Text('${l.day}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.terracota)),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text(unir(['${hora(l)} h', n.lugar]), style: const TextStyle(fontSize: 12, color: AppColors.gris)),
          ]),
        ),
      ]),
    );
  }

  Widget _texto(String texto) {
    const estilo = TextStyle(fontSize: 14);
    return LayoutBuilder(builder: (context, c) {
      final medida = TextPainter(
        text: TextSpan(text: texto, style: DefaultTextStyle.of(context).style.merge(estilo)),
        maxLines: 3,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: c.maxWidth);
      final largo = medida.didExceedMaxLines;
      medida.dispose();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(texto,
            style: estilo,
            maxLines: _abierta ? null : 3,
            overflow: _abierta ? TextOverflow.visible : TextOverflow.ellipsis),
        if (largo)
          TextButton(
            onPressed: () => setState(() => _abierta = !_abierta),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.terracota),
            child: Text(_abierta ? 'Ver menos' : 'Ver más'),
          ),
      ]);
    });
  }

  Widget _accion(IconData icono, String texto, VoidCallback alTocar) => Expanded(
        child: TextButton.icon(
          onPressed: alTocar,
          icon: Icon(icono, size: 18),
          label: Text(texto),
          style: TextButton.styleFrom(foregroundColor: AppColors.gris, minimumSize: const Size.fromHeight(44)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final inicio = n.inicio;
    final texto = (n.contenido ?? '').isNotEmpty ? n.contenido! : (n.resumen ?? '');
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.blanco,
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.borde)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _encabezado(),
        if (n.imagenOriginalUrl != null) _imagen(n.imagenOriginalUrl!),
        if (inicio != null)
          _datosEvento(inicio)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Text(n.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        if (inicio == null && (n.lugar ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Align(alignment: Alignment.centerLeft, child: Etiqueta('📍 ${n.lugar}')),
          ),
        if (texto.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: _texto(texto)),
        const Divider(height: 1, color: AppColors.borde),
        Row(children: [
          _accion(Icons.share, 'Compartir', () => compartir(n)),
          if (inicio != null) _accion(Icons.event, 'Agendar', () => agendar(n)),
        ]),
      ]),
    );
  }
}

/// Imagen en pantalla completa, con zoom.
class _ImagenCompleta extends StatelessWidget {
  final String url;
  const _ImagenCompleta(this.url);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: SafeArea(
          child: InteractiveViewer(
            maxScale: 5,
            child: SizedBox.expand(
              child: Image.network(url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Center(
                      child: Text('No se pudo cargar la imagen', style: TextStyle(color: Colors.white)))),
            ),
          ),
        ),
      );
}
