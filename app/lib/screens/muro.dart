import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../acciones.dart';
import '../models.dart';
import '../theme.dart';
import 'fechas.dart';

/// Publicación de muro, usada en Eventos y en Avisos.
class Publicacion extends StatefulWidget {
  final String icono, autor, subtitulo, titulo, texto;
  final String? imagenUrl, lugar;
  final DateTime? inicio;

  /// En eventos la fecha se destaca en un recuadro; en avisos va en una línea.
  final bool recuadroFecha;
  final VoidCallback alCompartir;
  final VoidCallback? alAgendar;

  const Publicacion({
    super.key,
    required this.icono,
    required this.autor,
    required this.subtitulo,
    required this.titulo,
    required this.texto,
    required this.alCompartir,
    this.alAgendar,
    this.imagenUrl,
    this.lugar,
    this.inicio,
    this.recuadroFecha = false,
  });

  /// Evento grande (tipo de contenido Noticia).
  factory Publicacion.evento(Noticia n) {
    final oficial = n.tipo == 'oficial';
    final inicio = n.inicio;
    return Publicacion(
      key: ValueKey(n.id),
      icono: oficial ? '🏛️' : '🎉',
      autor: oficial ? 'Ayuntamiento' : ((n.organizador ?? '').isNotEmpty ? n.organizador! : 'Organizador'),
      subtitulo: fecha(n.publicadaEn),
      titulo: n.titulo,
      texto: (n.contenido ?? '').isNotEmpty ? n.contenido! : (n.resumen ?? ''),
      imagenUrl: n.imagenOriginalUrl,
      lugar: n.lugar,
      inicio: inicio,
      recuadroFecha: true,
      alCompartir: () => compartir([n.titulo, n.resumen, n.lugar]),
      alAgendar: inicio == null
          ? null
          : () => agendar(titulo: n.titulo, inicio: inicio, fin: n.fin, lugar: n.lugar, detalle: n.resumen),
    );
  }

  /// Aviso de la parroquia o del Ayuntamiento.
  factory Publicacion.aviso(Aviso a) {
    final parroquia = a.emisor != 'ayuntamiento';
    final inicio = a.fecha;
    return Publicacion(
      key: ValueKey(a.id),
      icono: parroquia ? '⛪' : '🏛️',
      autor: parroquia ? 'Parroquia' : 'Ayuntamiento',
      subtitulo: fecha(a.publicadoEn),
      titulo: a.titulo,
      texto: a.contenido ?? '',
      imagenUrl: a.imagenOriginalUrl,
      lugar: a.lugar,
      inicio: inicio,
      alCompartir: () => compartir([a.titulo, a.contenido, a.lugar]),
      alAgendar: inicio == null
          ? null
          : () => agendar(titulo: a.titulo, inicio: inicio, lugar: a.lugar, detalle: a.contenido),
    );
  }

  @override
  State<Publicacion> createState() => _PublicacionState();
}

class _PublicacionState extends State<Publicacion> {
  bool _abierta = false;

  Widget _encabezado() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        CircleAvatar(backgroundColor: AppColors.tag, child: Text(widget.icono)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.autor, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(widget.subtitulo, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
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
          child: CachedNetworkImage(
            imageUrl: url,
            width: double.infinity,
            fit: BoxFit.contain,
            placeholder: (_, _) => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            errorWidget: (_, _, _) =>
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
            Text(widget.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text(unir(['${hora(l)} h', widget.lugar]), style: const TextStyle(fontSize: 12, color: AppColors.gris)),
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
    final inicio = widget.inicio;
    final recuadro = widget.recuadroFecha && inicio != null;
    final cuando = widget.recuadroFecha || inicio == null ? '' : '📅 ${fecha(inicio)}, ${hora(inicio)} h';
    final detalle = recuadro ? '' : unir([cuando, (widget.lugar ?? '').isEmpty ? null : '📍 ${widget.lugar}']);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.blanco,
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.borde)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _encabezado(),
        if (widget.imagenUrl != null) _imagen(widget.imagenUrl!),
        if (recuadro)
          _datosEvento(inicio)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Text(widget.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        if (detalle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
          ),
        if (widget.texto.isNotEmpty)
          Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: _texto(widget.texto))
        else
          const SizedBox(height: 8),
        const Divider(height: 1, color: AppColors.borde),
        Row(children: [
          _accion(Icons.share, 'Compartir', widget.alCompartir),
          if (widget.alAgendar != null) _accion(Icons.event, 'Agendar', widget.alAgendar!),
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
              child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => const Center(
                      child: Text('No se pudo cargar la imagen', style: TextStyle(color: Colors.white)))),
            ),
          ),
        ),
      );
}
