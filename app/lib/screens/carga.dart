import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme.dart';

/// Cubre la app 6 segundos con la animación de carga. La app se construye debajo.
class PantallaDeCarga extends StatefulWidget {
  final Widget child;
  const PantallaDeCarga({super.key, required this.child});

  @override
  State<PantallaDeCarga> createState() => _CargaState();
}

class _CargaState extends State<PantallaDeCarga> {
  static const _duracion = Duration(seconds: 6);
  bool _lista = false;

  @override
  void initState() {
    super.initState();
    // Los 6 segundos se cuentan desde que se dibuja el primer cuadro.
    WidgetsBinding.instance.addPostFrameCallback((_) => _esperar());
  }

  Future<void> _esperar() async {
    // Siempre dura 6 segundos exactos (dos vueltas de la animación); la animación se repite en bucle hasta entonces.
    await Future<void>.delayed(_duracion);
    if (mounted) setState(() => _lista = true);
  }

  // Animación del logo (assets/carga_ao.json); si no se puede leer, no ocupa espacio.
  Widget _animacion() {
    // Grande en tabletas, más chica en pantallas pequeñas.
    final lado = (MediaQuery.sizeOf(context).shortestSide * 0.65).clamp(180.0, 340.0);
    // El dibujo ocupa solo el tercio central del cuadro de 512 px (el resto es transparente). Align con
    // heightFactor recorta ese espacio vacío del diseño sin cortar nada de lo que se pinta, y así el texto queda pegado.
    return Align(
      widthFactor: 1,
      heightFactor: 0.55,
      child: Lottie.asset(
        'assets/carga_ao.json',
        width: lado,
        height: lado,
        fit: BoxFit.contain,
        repeat: true,
        frameRate: FrameRate.max, // sigue la frecuencia de la pantalla: movimiento más fluido
        errorBuilder: (_, _, _) => SizedBox(width: lado, height: lado),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        if (!_lista)
          Positioned.fill(
            child: Material(
              color: AppColors.blanco,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  _animacion(),
                  const SizedBox(height: 4),
                  const Text('Mi Municipio: AO',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  const Text('Cargando…', style: TextStyle(fontSize: 16, color: AppColors.gris)),
                ]),
              ),
            ),
          ),
      ]);
}
