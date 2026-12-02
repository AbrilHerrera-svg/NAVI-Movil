import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/widgets/etiqueta_seccion_navi.dart';

/// Color asociado a cada estado de pedido, usado tanto en el chip del
/// encabezado como en cualquier otro lugar que necesite distinguirlos.
Color colorEstadoPedido(String estado) {
  switch (estado) {
    case 'Listo':
      return const Color(0xFF2F9E44);
    case 'Cancelado':
      return Colors.redAccent;
    case 'Recogido':
      return const Color(0xFFAC8572);
    default:
      return const Color(0xFF5960A1);
  }
}

/// Folio del pedido + chip de su estado actual, encabezando la pantalla de
/// seguimiento.
class EncabezadoPedidoNavi extends StatelessWidget {
  const EncabezadoPedidoNavi({super.key, required this.pedido});

  static const Color _naviOscuro = Color(0xFF2B2F5E);
  static const Color _naviCafe = Color(0xFFAC8572);

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final color = colorEstadoPedido(pedido.estado);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EtiquetaSeccionNavi(texto: 'SEGUIMIENTO DE PEDIDO', color: _naviCafe),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Folio ${pedido.folio.isEmpty ? '—' : pedido.folio}',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  color: _naviOscuro,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color, width: 1.2),
              ),
              child: Text(
                pedido.estado,
                style: GoogleFonts.hankenGrotesk(fontSize: 12, fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
