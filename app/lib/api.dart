import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'models.dart';

class Api {
  static Future<List<dynamic>> _lista(String ruta) async {
    final r = await http.get(Uri.parse('$apiBase$ruta')).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('Error ${r.statusCode}');
    return (jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>)['data'] as List;
  }

  static Future<List<Categoria>> categorias() async =>
      (await _lista('/api/categorias?populate=padre&pagination[pageSize]=100&sort=orden'))
          .map((e) => Categoria.fromJson(e as Map<String, dynamic>))
          .toList();

  static Future<List<Negocio>> negocios() async => (await _lista(
          '/api/negocios?populate[categoriaPrincipal]=true&populate[categoriaSecundaria]=true&populate[logo]=true&populate[fotos]=true&pagination[pageSize]=100&sort=nombre'))
      .map((e) => Negocio.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<List<dynamic>> _listaQ(String ruta, Map<String, String> q) async {
    final u = Uri.parse(apiBase).replace(path: ruta, queryParameters: q);
    final r = await http.get(u).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('Error ${r.statusCode}');
    return (jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>)['data'] as List;
  }

  // Solo lo que no ha caducado (sin fecha de caducidad, o con fecha futura).
  static Map<String, String> _vigentes() => {
        'filters[\$or][0][fechaCaducidad][\$null]': 'true',
        'filters[\$or][1][fechaCaducidad][\$gte]': DateTime.now().toUtc().toIso8601String(),
        'populate[imagen]': 'true',
        'sort': 'publishedAt:desc',
        'pagination[pageSize]': '50',
      };

  static Future<List<Noticia>> noticias() async => (await _listaQ('/api/noticias', _vigentes()))
      .map((e) => Noticia.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<List<Aviso>> avisos() async =>
      // El servidor solo entrega los avisos parroquiales autorizados.
      (await _listaQ('/api/avisos-parroquiales', _vigentes()))
          .map((e) => Aviso.fromJson(e as Map<String, dynamic>))
          .toList();

  /// Registra una métrica anónima. Si falla, no importa: no se avisa al usuario.
  static void metrica(String entidad, String id, String tipo) {
    http
        .post(
          Uri.parse('$apiBase/api/metricas/registrar'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'entidad': entidad, 'entidadId': id, 'tipo': tipo}),
        )
        .catchError((_) => http.Response('', 500));
  }
}
