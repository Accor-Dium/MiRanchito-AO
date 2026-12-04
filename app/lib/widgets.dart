import 'package:flutter/material.dart';
import 'acciones.dart';
import 'models.dart';
import 'screens/ficha.dart';
import 'theme.dart';

class Etiqueta extends StatelessWidget {
  final String texto;
  final bool verde;
  final Color? fondo;
  const Etiqueta(this.texto, {super.key, this.verde = false, this.fondo});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: fondo ?? (verde ? AppColors.verdeFondo : AppColors.tag),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(texto,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: verde ? AppColors.verde : AppColors.tinta)),
      );
}

class Logo extends StatelessWidget {
  final String? url;
  const Logo(this.url, {super.key});

  Widget _vacio() => Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        color: const Color(0xFFEADFC8),
        child: const Text('🏪', style: TextStyle(fontSize: 22)),
      );

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: url == null
            ? _vacio()
            : Image.network(url!, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _vacio()),
      );
}

class BotonesContacto extends StatelessWidget {
  final Negocio n;
  const BotonesContacto(this.n, {super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: FilledButton(onPressed: () => llamar(n), child: const Text('📞 Llamar'))),
        const SizedBox(width: 8),
        Expanded(child: OutlinedButton(onPressed: () => whatsapp(n), child: const Text('💬 WhatsApp'))),
      ]);
}

class NegocioCard extends StatelessWidget {
  final Negocio n;
  const NegocioCard(this.n, {super.key});

  @override
  Widget build(BuildContext context) {
    final detalle = [
      if ((n.direccion ?? '').isNotEmpty) '📍 ${n.direccion}',
      if ((n.horario ?? '').isNotEmpty) '🕒 ${n.horario}',
    ].join(' · ');
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FichaScreen(negocio: n))),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borde),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Logo(n.logoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(n.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  Etiqueta(n.principal?.nombre ?? 'Sin categoría'),
                  if (n.servicioDomicilio) const Etiqueta('🛵 A domicilio', verde: true),
                ]),
                if (detalle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(detalle, style: const TextStyle(fontSize: 12, color: AppColors.gris)),
                ],
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          BotonesContacto(n),
        ]),
      ),
    );
  }
}
