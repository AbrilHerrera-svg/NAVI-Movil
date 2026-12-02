import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/widgets/etiqueta_seccion_navi.dart';
import 'package:navi/widgets/tarjeta_blanca_navi.dart';

/// Tarjeta con la hora estimada del pedido, o "¡Ya puedes pasar!" una vez
/// que ya está listo o fue recogido.
class TiempoEstimadoPedido extends StatelessWidget {
  const TiempoEstimadoPedido({super.key, required this.pedido});

  static const Color _naviMorado = Color(0xFF5960A1);
  static const Color _naviOscuro = Color(0xFF2B2F5E);
  static const Color _fondoSuave = Color(0xFFEEF0FB);

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final listo = pedido.estado == 'Listo' || pedido.estado == 'Recogido';

    return TarjetaBlancaNavi(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(color: _fondoSuave, shape: BoxShape.circle),
            child: Icon(listo ? Icons.check_circle_outline : Icons.schedule, color: _naviMorado),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EtiquetaSeccionNavi(texto: 'TIEMPO ESTIMADO'),
                const SizedBox(height: 2),
                Text(
                  listo ? '¡Ya puedes pasar!' : pedido.horaEstimada,
                  style: GoogleFonts.bricolageGrotesque(fontSize: 18, fontWeight: FontWeight.w800, color: _naviOscuro),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
