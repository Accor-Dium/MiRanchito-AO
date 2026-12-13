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
                  // La pestaña activa se lleva más lugar para que quepa su nombre, incluso con letra grande.
                  Expanded(
                    flex: i == seleccionado ? 4 : 1,
                    child: _Pestana(destino: destinos[i], activa: i == seleccionado, alTocar: () => alElegir(i)),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pestana extends StatelessWidget {
  const _Pestana({required this.destino, required this.activa, required this.alTocar});

  final DestinoBarra destino;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: activa,
        label: destino.nombre,
        onTap: alTocar,
        child: ExcludeSemantics(
          // Sin InkWell: su resplandor oscuro cubría toda la franja de la pestaña y no seguía la animación de la cápsula.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: alTocar,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                height: 44,
                constraints: const BoxConstraints(minWidth: 36),
                padding: EdgeInsets.symmetric(horizontal: activa ? 14 : 0),
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: activa ? AppColors.tag : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(destino.icono, style: const TextStyle(fontSize: 21)),
                  if (activa)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          destino.nombre,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primario),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      );
}
