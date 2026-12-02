import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/pedido.dart';

/// Banner morado con el mensaje del estado actual del pedido ("Tu pedido se
/// está preparando", "¡Listo para recoger!", etc.). No se muestra para
/// "Cancelado": ese caso lo cubre la tarjeta de estado de la orden.
class AvisoEnVivoPedido extends StatelessWidget {
  const AvisoEnVivoPedido({super.key, required this.pedido});

  static const Color _naviMorado = Color(0xFF5960A1);

  final Pedido pedido;

  ({IconData icono, String titulo, String subtitulo})? get _aviso {
    switch (pedido.estado) {
      case 'Nuevo':
        return (
          icono: Icons.point_of_sale_outlined,
          titulo: 'Tu pedido está confirmado',
          subtitulo: 'Lo estamos procesando en caja, folio ${pedido.folio}.',
        );
      case 'En preparación':
        return (
          icono: Icons.coffee_outlined,
          titulo: 'Tu pedido se está preparando',
          subtitulo: 'Nuestro barista ya está trabajando en tu folio ${pedido.folio}.',
        );
      case 'Listo':
        return (
          icono: Icons.notifications_active_outlined,
          titulo: '¡Tu pedido está listo para recoger!',
          subtitulo: 'Acércate al mostrador con tu folio ${pedido.folio}.',
        );
      case 'Recogido':
        return (
          icono: Icons.task_alt_outlined,
          titulo: 'Pedido entregado',
          subtitulo: 'Gracias por tu compra, folio ${pedido.folio}.',
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final aviso = _aviso;
    if (aviso == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _naviMorado,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x335960A1), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 3),
            decoration: const BoxDecoration(color: Color(0xFF8CE99A), shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Icon(aviso.icono, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AVISO EN VIVO',
                  style: GoogleFonts.hankenGrotesk(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  aviso.titulo,
                  style: GoogleFonts.bricolageGrotesque(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  aviso.subtitulo,
                  style: GoogleFonts.hankenGrotesk(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
