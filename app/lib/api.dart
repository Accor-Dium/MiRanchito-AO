import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';
import 'models.dart';

class Api {
  /// Cuánto tiempo se reutiliza lo guardado en el teléfono antes de volver a pedirlo.
  /// El directorio cambia poco (15 min); eventos y avisos se quieren ver pronto (2 min).
  static const _vidaDirectorio = Duration(minutes: 15);
  static const _vidaPublicaciones = Duration(minutes: 2);
  static final Map<String, Future<List<dynamic>>> _enCurso = {};
  static final Set<String> _renovando = {};
  static final Set<String> _forzadas = {};

  /// Sube cada vez que una renovación en segundo plano trae datos distintos a los que se mostraron.
  /// Las pantallas lo escuchan para volver a leer (ya desde la copia nueva, sin red).
  static final ValueNotifier<int> cambios = ValueNotifier(0);

  /// Si dos pantallas piden lo mismo a la vez, se hace una sola petición.
  static Future<List<dynamic>> _conCache(String clave, Duration vida, Future<List<dynamic>> Function() pedir) =>
      _enCurso.putIfAbsent(clave, () async {
        try {
          return await _cache(clave, vida, pedir);
        } finally {
          _enCurso.remove(clave);
        }
      });

  /// Usa la copia guardada si es más nueva que [vida]. Si es más vieja, la entrega de inmediato
  /// y la renueva en segundo plano (avisa por [cambios] si algo cambió). Sin copia, espera al servidor.
  /// Tras [invalidar] (jalar para actualizar) sí espera al servidor, y si falla usa la copia.
  static Future<List<dynamic>> _cache(String clave, Duration vida, Future<List<dynamic>> Function() pedir) async {
    SharedPreferences? p;
    try {
      p = await SharedPreferences.getInstance();
    } catch (_) {}
    List<dynamic>? copia;
    int? hora;
    if (p != null) {
      hora = p.getInt('hora:$clave');
      final texto = p.getString('cache:$clave');
      if (texto != null) {
        try {
          copia = jsonDecode(texto) as List;
        } catch (_) {}
      }
    }
    final forzar = _forzadas.remove(clave);
    final ahora = DateTime.now().millisecondsSinceEpoch;
    if (copia != null && !forzar) {
      final vigente = hora != null && ahora >= hora && ahora - hora < vida.inMilliseconds;
      if (!vigente) _renovar(clave, pedir, copia, p);
      return copia;
    }
    try {
      final datos = await pedir();
      await _guardar(p, clave, datos);
      return datos;
    } catch (_) {
      if (copia != null) return copia;
      rethrow;
    }
  }

  static Future<void> _guardar(SharedPreferences? p, String clave, List<dynamic> datos) async {
    if (p == null) return;
    await p.setString('cache:$clave', jsonEncode(datos));
    await p.setInt('hora:$clave', DateTime.now().millisecondsSinceEpoch);
  }

  static void _renovar(String clave, Future<List<dynamic>> Function() pedir, List<dynamic> copia, SharedPreferences? p) {
    if (!_renovando.add(clave)) return;
    unawaited(() async {
      try {
        final datos = await pedir();
        await _guardar(p, clave, datos);
        if (jsonEncode(datos) != jsonEncode(copia)) cambios.value++;
      } catch (_) {
        // Sin conexión: se sigue mostrando la copia, sin molestar al usuario.
      } finally {
        _renovando.remove(clave);
      }
    }());
  }

  @visibleForTesting
  static Future<List<dynamic>> cacheParaPruebas(String clave, Duration vida, Future<List<dynamic>> Function() pedir) =>
      _cache(clave, vida, pedir);

  /// Marca todo como vencido: la siguiente consulta va al servidor (jalar para actualizar).
  /// Las copias quedan como respaldo por si no hay conexión.
  static Future<void> invalidar() async {
    try {
      final p = await SharedPreferences.getInstance();
      for (final k in p.getKeys().where((k) => k.startsWith('hora:')).toList()) {
        _forzadas.add(k.substring(5));
        await p.remove(k);
      }
    } catch (_) {}
  }

  static Future<List<dynamic>> _lista(String ruta) => _conCache(ruta, _vidaDirectorio, () async {
        final r = await http.get(Uri.parse('$apiBase$ruta')).timeout(const Duration(seconds: 15));
        if (r.statusCode != 200) throw Exception('Error ${r.statusCode}');
        return (jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>)['data'] as List;
      });

  static Future<List<Categoria>> categorias() async =>
      (await _lista('/api/categorias?populate=padre&pagination[pageSize]=100&sort=orden'))
          .map((e) => Categoria.fromJson(e as Map<String, dynamic>))
          .toList();

  static Future<List<Negocio>> negocios() async => (await _lista(
          '/api/negocios?populate[categoriaPrincipal]=true&populate[categoriaSecundaria]=true&populate[logo]=true&populate[fotos]=true&pagination[pageSize]=100&sort=nombre'))
      .map((e) => Negocio.fromJson(e as Map<String, dynamic>))
      .toList();

  // La clave es solo la ruta: los filtros cambian con la hora y no deben crear una copia nueva cada vez.
  static Future<List<dynamic>> _listaQ(String ruta, Map<String, String> q) => _conCache(ruta, _vidaPublicaciones, () async {
        final u = Uri.parse(apiBase).replace(path: ruta, queryParameters: q);
        final r = await http.get(u).timeout(const Duration(seconds: 15));
        if (r.statusCode != 200) throw Exception('Error ${r.statusCode}');
        return (jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>)['data'] as List;
      });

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
