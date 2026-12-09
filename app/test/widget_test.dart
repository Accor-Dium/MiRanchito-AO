import 'package:flutter_test/flutter_test.dart';

import 'package:app/actualizacion.dart';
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

  test('Negocio con coordenadas', () {
    final n = Negocio.fromJson({...base, 'latitud': 19.8, 'longitud': '-101.0'});
    expect(n.tieneUbicacion, isTrue);
    expect(n.longitud, -101.0);
  });

  test('Coordenadas fuera de México no cuentan como ubicación', () {
    final n = Negocio.fromJson({...base, 'latitud': 19.8, 'longitud': 21.4});
    expect(n.tieneUbicacion, isFalse);
  });
}
