import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/barra_flotante.dart';

const _destinos = [
  DestinoBarra('📒', 'Directorio'),
  DestinoBarra('🎉', 'Eventos'),
  DestinoBarra('🔔', 'Avisos'),
  DestinoBarra('📍', 'Mapa'),
];

const _pantallas = <(String, double, double)>[
  ('celular chico 320x568', 320, 568),
  ('celular común 360x640', 360, 640),
  ('celular grande 412x915', 412, 915),
  ('tableta 800x1280', 800, 1280),
];

Future<void> _mostrar(WidgetTester tester, double ancho, double alto, double escala, int sel, ValueChanged<int> alElegir) async {
  tester.view.physicalSize = Size(ancho * 2, alto * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(escala)),
      child: child!,
    ),
    home: Scaffold(
      extendBody: true,
      body: const SizedBox.expand(),
      bottomNavigationBar: BarraFlotante(destinos: _destinos, seleccionado: sel, alElegir: alElegir),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  for (final (nombre, ancho, alto) in _pantallas) {
    for (final escala in [1.0, 1.3]) {
      for (var sel = 0; sel < _destinos.length; sel++) {
        testWidgets('Barra sin desbordes: $nombre, letra x$escala, pestaña $sel', (tester) async {
          await _mostrar(tester, ancho, alto, escala, sel, (_) {});
          expect(tester.takeException(), isNull);
          expect(find.text(_destinos[sel].nombre), findsOneWidget);
        });
      }
    }
  }

  testWidgets('Tocar una pestaña avisa cuál se eligió', (tester) async {
    int? elegida;
    await _mostrar(tester, 360, 640, 1.0, 0, (i) => elegida = i);
    await tester.tap(find.text('📍'));
    expect(elegida, 3);
  });

  testWidgets('Con el teclado abierto la barra se esconde', (tester) async {
    await _mostrar(tester, 360, 640, 1.0, 0, (_) {});
    expect(find.text('Directorio'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('Directorio'), findsNothing);
  });
}
