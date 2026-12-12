import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/models.dart';
import 'package:app/screens/muro.dart';
import 'package:app/widgets.dart';

/// Tamaños en dp (ancho, alto): celular chico, común, grande y tableta.
const _pantallas = <(String, double, double)>[
  ('celular chico 320x568', 320, 568),
  ('celular común 360x640', 360, 640),
  ('celular grande 412x915', 412, 915),
  ('tableta 800x1280', 800, 1280),
];

/// Letra normal y letra grande del sistema (el tope de la app es 1.3).
const _escalas = <double>[1.0, 1.3];

Future<void> _mostrar(WidgetTester tester, double ancho, double alto, double escala, Widget hijo) async {
  tester.view.physicalSize = Size(ancho * 2, alto * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(escala)),
      child: child!,
    ),
    home: Scaffold(body: ListView(children: [hijo])),
  ));
  await tester.pump();
}

void main() {
  final negocio = Negocio.fromJson({
    'documentId': 'n1',
    'nombre': 'Restaurante Los Tres Compadres de la Esquina Norte',
    'direccion': 'Avenida Independencia número 123, esquina con Calle Morelos, Centro',
    'horario': 'Lunes a sábado de 8:00 a 22:00 h, domingos de 9:00 a 18:00 h',
    'telefono': '4431234567',
    'servicioDomicilio': true,
    'categoriaPrincipal': {'documentId': 'c1', 'nombre': 'Restaurantes y comida preparada'},
    'categoriaSecundaria': {'documentId': 'c2', 'nombre': 'Antojitos mexicanos'},
  });

  final evento = Publicacion.evento(Noticia.fromJson({
    'documentId': 'e1',
    'titulo': 'Gran feria regional de la cosecha y el comercio local de Álvaro Obregón',
    'tipo': 'oficial',
    'contenido': 'Te invitamos a la feria. ' * 30,
    'lugar': 'Plaza principal, frente a la presidencia municipal',
    'fechaEventoInicio': '2026-12-20T18:30:00.000Z',
    'publishedAt': '2026-12-10T12:00:00.000Z',
  }));

  final aviso = Publicacion.aviso(Aviso.fromJson({
    'documentId': 'a1',
    'titulo': 'Misa solemne en honor a la patrona del pueblo y bendición de las familias',
    'tipo': 'comunicado',
    'emisor': 'parroquia',
    'contenido': 'Se invita a toda la comunidad. ' * 20,
    'lugar': 'Parroquia de San Francisco de Asís',
    'fechaEvento': '2026-12-12T01:00:00.000Z',
    'publishedAt': '2026-12-10T12:00:00.000Z',
  }));

  for (final (nombre, ancho, alto) in _pantallas) {
    for (final escala in _escalas) {
      final cuando = '$nombre, letra x$escala';
      testWidgets('Tarjeta de negocio sin desbordes: $cuando', (tester) async {
        await _mostrar(tester, ancho, alto, escala, Padding(padding: const EdgeInsets.all(16), child: NegocioCard(negocio)));
        expect(tester.takeException(), isNull);
      });
      testWidgets('Evento sin desbordes: $cuando', (tester) async {
        await _mostrar(tester, ancho, alto, escala, evento);
        expect(tester.takeException(), isNull);
      });
      testWidgets('Aviso sin desbordes: $cuando', (tester) async {
        await _mostrar(tester, ancho, alto, escala, aviso);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
