import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'actualizacion.dart';
import 'screens/carga.dart';
import 'screens/directorio.dart';
import 'screens/mapa.dart';
import 'screens/publicaciones.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _fijarOrientacion();
  runApp(const MiApp());
}

/// En celulares la app se queda vertical; en tabletas y plegables abiertos (lado corto de 600 dp o más) gira libre.
void _fijarOrientacion() {
  final v = WidgetsBinding.instance.platformDispatcher.views.first;
  final ladoCorto = v.physicalSize.shortestSide / v.devicePixelRatio;
  if (ladoCorto < 600) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  }
}

/// Ancho máximo del contenido: en tabletas y plegables no se estiran las tarjetas de borde a borde.
const double anchoMaximo = 720;

/// Tope de la letra grande del sistema: sigue escalando, pero sin romper chips, fechas ni botones.
const double escalaMaxima = 1.3;

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mi Municipio: AO',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: escalaMaxima,
          child: ColoredBox(
            color: AppColors.fondo,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: anchoMaximo), child: child),
            ),
          ),
        ),
        home: const PantallaDeCarga(child: Shell()),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  bool _mapaVisitado = false; // el mapa se carga hasta que se abre por primera vez

  @override
  void initState() {
    super.initState();
    // Se espera a que termine la pantalla de carga (6 s) antes de avisar de una versión nueva.
    Future.delayed(const Duration(seconds: 7), () {
      if (mounted) avisarSiHayActualizacion(context);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _i, children: [
          const DirectorioScreen(),
          const NoticiasScreen(),
          const AvisosScreen(),
          _mapaVisitado ? const MapaScreen() : const SizedBox.shrink(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (i) => setState(() {
            _i = i;
            if (i == 3) _mapaVisitado = true;
          }),
          destinations: const [
            NavigationDestination(icon: Text('📒', style: TextStyle(fontSize: 22)), label: 'Directorio'),
            NavigationDestination(icon: Text('🎉', style: TextStyle(fontSize: 22)), label: 'Eventos'),
            NavigationDestination(icon: Text('🔔', style: TextStyle(fontSize: 22)), label: 'Avisos'),
            NavigationDestination(icon: Text('📍', style: TextStyle(fontSize: 22)), label: 'Mapa'),
          ],
        ),
      );
}
