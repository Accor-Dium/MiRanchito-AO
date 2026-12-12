import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/actualizacion.dart';
import 'package:app/api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/models.dart';

void main() {
  test('Versiones: detecta cuando la de GitHub es más nueva', () {
    expect(esMasNueva('1.0.0', 'v1.0.1'), isTrue);
    expect(esMasNueva('1.0.9', '1.1.0'), isTrue);
    expect(esMasNueva('1.9.0', 'v2.0.0'), isTrue);
    expect(esMasNueva('1.0.0', 'v1.0.0'), isFalse);
    expect(esMasNueva('1.2.0+5', 'v1.2.0'), isFalse);
    expect(esMasNueva('1.2.0', 'v1.1.9'), isFalse);
    expect(esMasNueva('1.0.0', 'basura'), isFalse);
    expect(esMasNueva('1.0', 'v1.0.1'), isTrue);
  });

  final base = <String, dynamic>{'documentId': 'abc', 'nombre': 'Negocio de prueba'};

  test('Negocio sin datos opcionales', () {
    final n = Negocio.fromJson(base);
    expect(n.nombre, 'Negocio de prueba');
    expect(n.fotoUrl, isNull);
    expect(n.logoUrl, isNull);
    expect(n.servicioDomicilio, isFalse);
    expect(n.tieneUbicacion, isFalse);
  });

  test('Negocio toma la primera foto en tamaño medio', () {
    final n = Negocio.fromJson({
      ...base,
      'fotos': [
        {
          'url': 'https://ejemplo.test/grande.jpg',
          'formats': {
            'medium': {'url': 'https://ejemplo.test/media.jpg'},
          },
        },
        {'url': 'https://ejemplo.test/segunda.jpg'},
      ],
    });
    expect(n.fotoUrl, 'https://ejemplo.test/media.jpg');
  });

  test('La tarjeta usa la foto chica; sin ella, la mediana, y sin formatos, la original', () {
    Negocio con(Map<String, dynamic> foto) => Negocio.fromJson({
          ...base,
          'fotos': [foto],
        });
    final todas = con({
      'url': 'https://ejemplo.test/grande.jpg',
      'formats': {
        'small': {'url': 'https://ejemplo.test/chica.jpg'},
        'medium': {'url': 'https://ejemplo.test/media.jpg'},
      },
    });
    expect(todas.fotoMiniUrl, 'https://ejemplo.test/chica.jpg');
    expect(todas.fotoUrl, 'https://ejemplo.test/media.jpg');
    final sinFormatos = con({'url': 'https://ejemplo.test/grande.jpg'});
    expect(sinFormatos.fotoMiniUrl, 'https://ejemplo.test/grande.jpg');
    expect(Negocio.fromJson(base).fotoMiniUrl, isNull);
  });

  test('Negocio con coordenadas', () {
    final n = Negocio.fromJson({...base, 'latitud': 19.8, 'longitud': '-101.0'});
    expect(n.tieneUbicacion, isTrue);
    expect(n.longitud, -101.0);
  });

  test('Coordenadas fuera de México no cuentan como ubicación', () {
    final n = Negocio.fromJson({...base, 'latitud': 19.8, 'longitud': 21.4});
    expect(n.tieneUbicacion, isFalse);
  });

  group('Caché', () {
    const vida = Duration(minutes: 2);
    final vieja = DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch;

    test('Copia vencida: se entrega al instante y se renueva por detrás', () async {
      SharedPreferences.setMockInitialValues({'cache:t1': '["viejo"]', 'hora:t1': vieja});
      final servidor = Completer<List<dynamic>>();
      final avisos = Api.cambios.value;
      final r = await Api.cacheParaPruebas('t1', vida, () => servidor.future);
      expect(r, ['viejo']); // no esperó al servidor
      servidor.complete(['nuevo']);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(Api.cambios.value, avisos + 1);
      expect(await Api.cacheParaPruebas('t1', vida, () async => ['otro']), ['nuevo']);
    });

    test('Sin conexión se queda con la copia y no avisa', () async {
      SharedPreferences.setMockInitialValues({'cache:t2': '["viejo"]', 'hora:t2': vieja});
      final avisos = Api.cambios.value;
      final r = await Api.cacheParaPruebas('t2', vida, () async => throw Exception('sin red'));
      expect(r, ['viejo']);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(Api.cambios.value, avisos);
    });

    test('Sin copia espera al servidor', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await Api.cacheParaPruebas('t3', vida, () async => ['a']), ['a']);
    });

    test('Jalar para actualizar espera datos frescos', () async {
      SharedPreferences.setMockInitialValues({'cache:t4': '["viejo"]', 'hora:t4': vieja});
      await Api.invalidar();
      expect(await Api.cacheParaPruebas('t4', vida, () async => ['fresco']), ['fresco']);
    });
  });
}
