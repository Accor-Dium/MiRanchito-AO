import 'package:flutter/material.dart';
import 'actualizacion.dart';
import 'screens/carga.dart';
import 'screens/directorio.dart';
import 'screens/mapa.dart';
import 'screens/publicaciones.dart';
import 'theme.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mi Municipio: AO',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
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
    // Se espera a que termine la pantalla de carga antes de avisar de una versión nueva.
    Future.delayed(const Duration(seconds: 5), () {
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
