// Emulador Android: 10.0.2.2 apunta a tu computadora.
// Teléfono real: flutter run --dart-define=API_BASE=http://IP-DE-TU-PC:1337
const String apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:1337');

// Identifica a la app ante OpenStreetMap; con el nombre de plantilla (com.example.app) bloquean los mosaicos.
const String userAgentMapa = 'mx.alvaroobregon.miranchito/1.0 (app municipal Alvaro Obregon)';

String? urlAbsoluta(String? u) => u == null ? null : (u.startsWith('http') ? u : '$apiBase$u');
