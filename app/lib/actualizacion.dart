import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Repositorio donde se publican las versiones (GitHub Releases).
const String repositorio = 'Accor-Dium/MiRanchito-AO';

/// Versión más nueva encontrada en GitHub y el enlace para descargarla.
class VersionNueva {
  final String version, url;
  const VersionNueva(this.version, this.url);
}

/// Verdadero si [remota] es mayor que [actual]. Acepta "v1.2.3", "1.2.3+4" y "1.2.3-beta".
bool esMasNueva(String actual, String remota) {
  List<int> partes(String v) => v
      .trim()
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split(RegExp(r'[+-]'))
      .first
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final a = partes(actual), r = partes(remota);
  final n = a.length > r.length ? a.length : r.length;
  for (var i = 0; i < n; i++) {
    final x = i < a.length ? a[i] : 0, y = i < r.length ? r[i] : 0;
    if (y != x) return y > x;
  }
  return false;
}

/// Consulta el último Release de GitHub. Devuelve null si no hay nada nuevo o si algo falla:
/// una revisión que no se pudo hacer nunca debe molestar al usuario.
Future<VersionNueva?> buscarActualizacion() async {
  try {
    final info = await PackageInfo.fromPlatform();
    final r = await http
        .get(Uri.parse('https://api.github.com/repos/$repositorio/releases/latest'),
            headers: {'Accept': 'application/vnd.github+json'})
        .timeout(const Duration(seconds: 8));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    final etiqueta = j['tag_name'] as String? ?? '';
    if (!esMasNueva(info.version, etiqueta)) return null;
    String? apk;
    for (final a in (j['assets'] as List? ?? const [])) {
      final nombre = ((a as Map)['name'] as String? ?? '').toLowerCase();
      if (nombre.endsWith('.apk')) {
        apk = a['browser_download_url'] as String?;
        break;
      }
    }
    return VersionNueva(
      etiqueta.replaceFirst(RegExp(r'^[vV]'), ''),
      apk ?? j['html_url'] as String? ?? 'https://github.com/$repositorio/releases/latest',
    );
  } catch (_) {
    return null;
  }
}

bool _revisada = false;

/// Revisa una vez por arranque y, si hay una versión nueva, ofrece descargarla.
Future<void> avisarSiHayActualizacion(BuildContext context) async {
  if (_revisada) return;
  _revisada = true;
  final nueva = await buscarActualizacion();
  if (nueva == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hay una versión nueva'),
      content: Text('Ya está disponible la versión ${nueva.version}. Actualiza para tener las últimas mejoras.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Después')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: () {
            launchUrl(Uri.parse(nueva.url), mode: LaunchMode.externalApplication);
            Navigator.of(ctx).pop();
          },
          child: const Text('Actualizar'),
        ),
      ],
    ),
  );
}
