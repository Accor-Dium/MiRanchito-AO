import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../theme.dart';

/// Cubre la app mientras terminan de cargar las fuentes. La app se construye debajo.
class PantallaDeCarga extends StatefulWidget {
  final Widget child;
  const PantallaDeCarga({super.key, required this.child});

  @override
  State<PantallaDeCarga> createState() => _CargaState();
}

class _CargaState extends State<PantallaDeCarga> {
  static const _duracion = Duration(seconds: 3);
  bool _lista = false;

  @override
  void initState() {
    super.initState();
    // Se espera al primer cuadro para que ya se hayan pedido las fuentes.
    WidgetsBinding.instance.addPostFrameCallback((_) => _esperar());
  }

  Future<void> _esperar() async {
    // Dura 3 segundos; solo se alarga si las fuentes aún no terminan de cargar.
    await Future.wait([Future<void>.delayed(_duracion), _fuentes()]);
    if (mounted) setState(() => _lista = true);
  }

  Future<void> _fuentes() async {
    try {
      // Con mala señal no se bloquea la app más de 20 segundos.
      await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 20));
    } catch (_) {
      // Sin la fuente se sigue con la del sistema.
    }
  }

  // Animación del logo (assets/carga_ao.json); si no se puede leer, no ocupa espacio.
  Widget _animacion() => Lottie.asset(
        'assets/carga_ao.json',
        width: 260,
        height: 260,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox(width: 260, height: 260),
      );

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
                  const SizedBox(height: 8),
                  const Text('Mi Municipio: AO',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  const Text('Cargando…', style: TextStyle(color: AppColors.gris)),
                ]),
              ),
            ),
          ),
      ]);
}
