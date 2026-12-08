import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'acciones.dart';
import 'models.dart';
import 'screens/ficha.dart';
import 'theme.dart';

/// Óvalo de filtro cuyo ancho siempre se ajusta al texto completo.
class FiltroOvalo extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback alTocar;
  const FiltroOvalo(this.texto, {super.key, required this.activo, required this.alTocar});

  @override
  Widget build(BuildContext context) => Center(
        widthFactor: 1,
        child: Semantics(
          button: true,
          selected: activo,
          child: Material(
            color: activo ? AppColors.terracota : AppColors.blanco,
            shape: StadiumBorder(side: BorderSide(color: activo ? AppColors.terracota : AppColors.borde)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: alTocar,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                child: Text(texto,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13, color: activo ? AppColors.blanco : AppColors.tinta)),
              ),
            ),
          ),
        ),
      );
}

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

/// Imagen de la tarjeta: primera foto; si no hay, el logo completo; si no, un icono.
class ImagenNegocio extends StatelessWidget {
  final Negocio n;
  const ImagenNegocio(this.n, {super.key});

  static const double lado = 96;

  Widget _vacio() => const Center(child: Text('🏪', style: TextStyle(fontSize: 40)));

  @override
  Widget build(BuildContext context) {
    final url = n.fotoUrl ?? n.logoUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: lado,
        height: lado,
        color: AppColors.blanco,
        child: url == null
            ? _vacio()
            : CachedNetworkImage(
                imageUrl: url,
                fit: n.fotoUrl != null ? BoxFit.cover : BoxFit.contain,
                errorWidget: (_, _, _) => _vacio()),
      ),
    );
  }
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
            ImagenNegocio(n),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(n.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 4),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  Etiqueta(n.principal?.nombre ?? 'Sin categoría'),
                  if (n.secundaria != null) Etiqueta(n.secundaria!.nombre, fondo: AppColors.grisClaro),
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
