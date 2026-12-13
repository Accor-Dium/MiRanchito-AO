import 'package:flutter/material.dart';

import 'theme.dart';

/// Encabezado compacto de las cuatro pestañas: nombre de la app (con conteo o acción a la derecha),
/// buscador opcional y filas de filtros. No lleva título grande: la barra de abajo ya dice en qué pestaña estás.
class EncabezadoAO extends StatelessWidget {
  const EncabezadoAO({super.key, this.conteo, this.accion, this.buscador, this.filas = const []});

  /// Texto chico a la derecha del nombre, por ejemplo «23 negocios».
  final String? conteo;

  /// Botón a la derecha del nombre (en el mapa, actualizar).
  final Widget? accion;

  /// Fila del buscador.
  final Widget? buscador;

  /// Filas de filtros (`FilaFiltros`). Al aparecer o desaparecer una, el encabezado crece o se encoge con animación.
  final List<Widget> filas;

  /// Alto de la franja con el nombre de la app; igual en todas las pestañas para que no brinque al cambiar.
  static const double altoMarca = 36;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: AppColors.encabezado,
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 6, bottom: 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, accion == null ? 16 : 8, 0),
            child: SizedBox(
              height: altoMarca,
              child: Row(children: [
                const Text(
                  'MI MUNICIPIO: AO',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: AppColors.primario),
                ),
                const Spacer(),
                if (conteo != null) Text(conteo!, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
                if (accion != null) accion!,
              ]),
            ),
          ),
          if (buscador != null) Padding(padding: const EdgeInsets.fromLTRB(16, 2, 16, 4), child: buscador),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: filas),
          ),
        ]),
      );
}

/// Fila de filtros que se desliza de lado: recibe `FiltroOvalo`s.
class FilaFiltros extends StatelessWidget {
  const FilaFiltros(this.chips, {super.key});

  final List<Widget> chips;

  static const double alto = 48;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: alto,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)],
        ),
      );
}
