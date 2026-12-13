import 'package:flutter/material.dart';

import 'theme.dart';

/// Una pestaña de la barra: un emoji y el nombre que se muestra cuando está activa.
class DestinoBarra {
  const DestinoBarra(this.icono, this.nombre);
  final String icono;
  final String nombre;
}

/// Barra de navegación flotante: cápsula blanca con borde, sin desenfoque (no pesa en celulares de gama baja).
/// Va en `Scaffold.bottomNavigationBar` con `extendBody: true`; el contenido recibe su alto en `MediaQuery.padding.bottom`.
class BarraFlotante extends StatelessWidget {
  const BarraFlotante({
    super.key,
    required this.destinos,
    required this.seleccionado,
    required this.alElegir,
  });

  final List<DestinoBarra> destinos;
  final int seleccionado;
  final ValueChanged<int> alElegir;

  static const double alto = 64;

  @override
  Widget build(BuildContext context) {
    // Con el teclado abierto la barra estorba: se esconde.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Material(
          color: AppColors.blanco,
          elevation: 2,
          shadowColor: Colors.black38,
          shape: const StadiumBorder(side: BorderSide(color: AppColors.borde)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: alto,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(children: [
                for (var i = 0; i < destinos.length; i++)
                  _Pestana(destino: destinos[i], activa: i == seleccionado, alTocar: () => alElegir(i)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una pestaña. Al activarse se ensancha hacia los lados (su espacio crece de 1 a 4 partes) y el nombre se va
/// descubriendo; la pestaña que se desactiva hace lo contrario. Con letra grande el contenido se encoge para no desbordar.
class _Pestana extends StatelessWidget {
  const _Pestana({required this.destino, required this.activa, required this.alTocar});

  final DestinoBarra destino;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(end: activa ? 1 : 0),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Expanded(
          flex: (100 + 300 * t).round(),
          child: Semantics(
            button: true,
            selected: activa,
            label: destino.nombre,
            onTap: alTocar,
            child: ExcludeSemantics(
              // GestureDetector y no InkWell: la tinta oscura del InkWell cubría toda la franja de la pestaña.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: alTocar,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(color: AppColors.tag.withValues(alpha: t), shape: const StadiumBorder()),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(destino.icono, style: const TextStyle(fontSize: 21)),
                            if (t > 0)
                              ClipRect(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: t,
                                  child: Opacity(
                                    opacity: t,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: Text(
                                        destino.nombre,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primario,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
