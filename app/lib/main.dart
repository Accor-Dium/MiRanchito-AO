import 'package:flutter/material.dart';
import 'screens/carga.dart';
import 'screens/directorio.dart';
import 'screens/publicaciones.dart';
import 'theme.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'App municipal',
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

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _i, children: const [
          DirectorioScreen(),
          NoticiasScreen(),
          AvisosScreen(),
          _Pronto('📍 Mapa'),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: (i) => setState(() => _i = i),
          destinations: const [
            NavigationDestination(icon: Text('📒', style: TextStyle(fontSize: 22)), label: 'Directorio'),
            NavigationDestination(icon: Text('📰', style: TextStyle(fontSize: 22)), label: 'Noticias'),
            NavigationDestination(icon: Text('🔔', style: TextStyle(fontSize: 22)), label: 'Avisos'),
            NavigationDestination(icon: Text('📍', style: TextStyle(fontSize: 22)), label: 'Mapa'),
          ],
        ),
      );
}

class _Pronto extends StatelessWidget {
  final String titulo;
  const _Pronto(this.titulo);

  @override
  Widget build(BuildContext context) => Center(
        child: Text('$titulo\nPróximamente', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
      );
}
