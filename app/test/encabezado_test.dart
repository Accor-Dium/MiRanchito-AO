import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/encabezado.dart';
import 'package:app/widgets.dart';

const _pantallas = <(String, double, double)>[
  ('celular chico 320x568', 320, 568),
  ('celular común 360x640', 360, 640),
  ('celular grande 412x915', 412, 915),
  ('tableta 800x1280', 800, 1280),
];

Future<void> _mostrar(WidgetTester tester, double ancho, double alto, double escala, Widget encabezado) async {
  tester.view.physicalSize = Size(ancho * 2, alto * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(escala)),
      child: child!,
    ),
    home: Scaffold(body: Column(children: [encabezado, const Expanded(child: SizedBox.expand())])),
  ));
  await tester.pumpAndSettle();
}

Widget _fila(List<String> textos) =>
    FilaFiltros([for (var i = 0; i < textos.length; i++) FiltroOvalo(textos[i], activo: i == 0, alTocar: () {})]);

void main() {
  // Directorio: conteo, buscador con botón de limpiar y dos filas de filtros.
  final directorio = EncabezadoAO(
    conteo: '23 negocios',
    buscador: Row(children: [
      const Expanded(child: TextField(decoration: InputDecoration(hintText: '🔍 Buscar negocio o categoría'))),
      const SizedBox(width: 8),
      IconButton(onPressed: () {}, icon: const Icon(Icons.filter_alt_off_outlined)),
    ]),
    filas: [
      _fila(['🛵 Domicilio', 'Todos', 'Restaurantes y comida preparada', 'Tiendas']),
      _fila(['Todas', 'Antojitos mexicanos', 'Pizzas']),
    ],
  );
  // Mapa: conteo y botón de actualizar.
  final mapa = EncabezadoAO(
    conteo: '12 en el mapa',
    accion: IconButton(onPressed: () {}, icon: const Icon(Icons.refresh)),
    filas: [_fila(['Todos', 'Restaurantes y comida preparada'])],
  );
  // Eventos y avisos: solo la fila de filtros.
  final publicaciones = EncabezadoAO(filas: [_fila(['Todos', '🏛️ Ayuntamiento', '⛪ Parroquia'])]);

  final casos = <(String, Widget)>[
    ('directorio', directorio),
    ('mapa', mapa),
    ('eventos y avisos', publicaciones),
  ];

  for (final (nombre, ancho, alto) in _pantallas) {
    for (final escala in [1.0, 1.3]) {
      for (final (caso, encabezado) in casos) {
        testWidgets('Encabezado de $caso sin desbordes: $nombre, letra x$escala', (tester) async {
          await _mostrar(tester, ancho, alto, escala, encabezado);
          expect(tester.takeException(), isNull);
          expect(find.text('MI MUNICIPIO: AO'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('El encabezado ocupa poco: el contenido empieza arriba de la mitad en un celular chico', (tester) async {
    await _mostrar(tester, 320, 568, 1.0, directorio);
    final alto = tester.getSize(find.byType(EncabezadoAO)).height;
    expect(alto, lessThan(568 / 2));
  });
}
