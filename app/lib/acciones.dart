import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
import 'models.dart';

Future<void> _abrir(Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);

String? _digitos(String? s) {
  final d = (s ?? '').replaceAll(RegExp(r'\D'), '');
  if (d.isEmpty) return null;
  return d.length == 10 ? '52$d' : d;
}

Future<void> llamar(Negocio n) async {
  final t = (n.telefono ?? '').trim();
  if (t.isEmpty) return;
  Api.metrica('negocio', n.id, 'llamada');
  await _abrir(Uri(scheme: 'tel', path: t));
}

Future<void> whatsapp(Negocio n) async {
  final d = _digitos(n.whatsapp) ?? _digitos(n.telefono);
  if (d == null) return;
  Api.metrica('negocio', n.id, 'whatsapp');
  await _abrir(Uri.parse('https://wa.me/$d'));
}

Future<void> comoLlegar(Negocio n) async {
  if (!n.tieneUbicacion) return;
  Api.metrica('negocio', n.id, 'mapa');
  await _abrir(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${n.latitud},${n.longitud}'));
}

/// Comparte la publicación por WhatsApp; la persona elige el chat.
Future<void> compartir(Noticia n) {
  final texto = [n.titulo, n.resumen, n.lugar].where((p) => p != null && p.isNotEmpty).join('\n');
  return _abrir(Uri.https('wa.me', '/', {'text': texto}));
}

/// Abre Google Calendar con el evento prellenado. Sin fecha de fin se asume una hora.
Future<void> agendar(Noticia n) async {
  final inicio = n.inicio;
  if (inicio == null) return;
  final fin = (n.fin != null && n.fin!.isAfter(inicio)) ? n.fin! : inicio.add(const Duration(hours: 1));
  String f(DateTime d) => '${d.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'), '').split('.').first}Z';
  await _abrir(Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': n.titulo,
    'dates': '${f(inicio)}/${f(fin)}',
    'location': n.lugar ?? '',
    'details': n.resumen ?? '',
  }));
}
