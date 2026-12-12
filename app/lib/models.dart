import 'config.dart';

double? _num(dynamic v) => v == null ? null : double.tryParse(v.toString());

class Categoria {
  final String id;
  final String nombre;
  final String? icono;
  final String? padreId;
  final int orden;

  const Categoria({required this.id, required this.nombre, this.icono, this.padreId, this.orden = 0});

  factory Categoria.fromJson(Map<String, dynamic> j) => Categoria(
        id: j['documentId'] as String,
        nombre: j['nombre'] as String,
        icono: j['icono'] as String?,
        orden: (j['orden'] as num?)?.toInt() ?? 0,
        padreId: (j['padre'] as Map?)?['documentId'] as String?,
      );

  String get etiqueta => icono == null ? nombre : '$icono $nombre';
}

class Negocio {
  final String id;
  final String nombre;
  final String? descripcion, telefono, whatsapp, direccion, horario, logoUrl, fotoUrl, fotoMiniUrl;
  final double? latitud, longitud;
  final bool servicioDomicilio;
  final Categoria? principal, secundaria;

  const Negocio({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.telefono,
    this.whatsapp,
    this.direccion,
    this.horario,
    this.logoUrl,
    this.fotoUrl,
    this.fotoMiniUrl,
    this.latitud,
    this.longitud,
    this.servicioDomicilio = false,
    this.principal,
    this.secundaria,
  });

  factory Negocio.fromJson(Map<String, dynamic> j) {
    Categoria? cat(dynamic x) => x == null ? null : Categoria.fromJson(x as Map<String, dynamic>);
    final logo = j['logo'] as Map?;
    final chico = ((logo?['formats'] as Map?)?['small'] as Map?)?['url'] as String?;
    final fotos = j['fotos'] as List?;
    return Negocio(
      id: j['documentId'] as String,
      nombre: j['nombre'] as String,
      descripcion: j['descripcion'] as String?,
      telefono: j['telefono'] as String?,
      whatsapp: j['whatsapp'] as String?,
      direccion: j['direccion'] as String?,
      horario: j['horario'] as String?,
      logoUrl: urlAbsoluta(chico ?? logo?['url'] as String?),
      fotoUrl: fotos == null || fotos.isEmpty ? null : _imagen(fotos.first),
      // Para las tarjetas del directorio: la versión chica (500 px), que pesa mucho menos.
      fotoMiniUrl: fotos == null || fotos.isEmpty ? null : _imagen(fotos.first, formato: 'small'),
      latitud: _num(j['latitud']),
      longitud: _num(j['longitud']),
      servicioDomicilio: j['servicioDomicilio'] == true,
      principal: cat(j['categoriaPrincipal']),
      secundaria: cat(j['categoriaSecundaria']),
    );
  }

  /// Solo coordenadas dentro de México; así un dato mal capturado no sale en el mapa.
  bool get tieneUbicacion {
    final la = latitud, lo = longitud;
    return la != null && lo != null && la >= 14 && la <= 33 && lo >= -119 && lo <= -86;
  }
}

DateTime? _fechaDe(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

/// URL de la imagen en el tamaño pedido de Strapi (small, medium...); si no existe, la original.
String? _imagen(dynamic img, {String formato = 'medium'}) {
  final m = img as Map?;
  final chico = ((m?['formats'] as Map?)?[formato] as Map?)?['url'] as String?;
  return urlAbsoluta(chico ?? m?['url'] as String?);
}

class Noticia {
  final String id, titulo, tipo;
  final String? resumen, contenido, imagenUrl, imagenOriginalUrl, organizador, lugar;
  final DateTime? publicadaEn, inicio, fin;

  const Noticia({
    required this.id,
    required this.titulo,
    required this.tipo,
    this.resumen,
    this.contenido,
    this.imagenUrl,
    this.imagenOriginalUrl,
    this.organizador,
    this.lugar,
    this.publicadaEn,
    this.inicio,
    this.fin,
  });

  factory Noticia.fromJson(Map<String, dynamic> j) => Noticia(
        id: j['documentId'] as String,
        titulo: j['titulo'] as String,
        tipo: j['tipo'] as String? ?? 'oficial',
        resumen: j['resumen'] as String?,
        contenido: j['contenido'] as String?,
        imagenUrl: _imagen(j['imagen']),
        imagenOriginalUrl: urlAbsoluta((j['imagen'] as Map?)?['url'] as String?),
        organizador: j['organizador'] as String?,
        lugar: j['lugar'] as String?,
        publicadaEn: _fechaDe(j['publishedAt']),
        inicio: _fechaDe(j['fechaEventoInicio']),
        fin: _fechaDe(j['fechaEventoFin']),
      );
}

class Aviso {
  final String id, titulo, tipo, emisor;
  final String? contenido, imagenUrl, imagenOriginalUrl, lugar;
  final DateTime? fecha, publicadoEn;

  const Aviso({
    required this.id,
    required this.titulo,
    required this.tipo,
    this.emisor = 'parroquia',
    this.contenido,
    this.imagenUrl,
    this.imagenOriginalUrl,
    this.lugar,
    this.fecha,
    this.publicadoEn,
  });

  factory Aviso.fromJson(Map<String, dynamic> j) => Aviso(
        id: j['documentId'] as String,
        titulo: j['titulo'] as String,
        tipo: j['tipo'] as String? ?? 'comunicado',
        emisor: j['emisor'] as String? ?? 'parroquia',
        contenido: j['contenido'] as String?,
        imagenUrl: _imagen(j['imagen']),
        imagenOriginalUrl: urlAbsoluta((j['imagen'] as Map?)?['url'] as String?),
        lugar: j['lugar'] as String?,
        fecha: _fechaDe(j['fechaEvento']),
        publicadoEn: _fechaDe(j['publishedAt']),
      );
}
