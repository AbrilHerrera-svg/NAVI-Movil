import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/negocio.dart';
import 'package:navi/widgets/tarjeta_blanca_navi.dart';

/// Tarjeta con el nombre y dirección de la sucursal (GET
/// /api/settings/business). No se muestra si todavía no hay nombre cargado.
class TarjetaSucursalNavi extends StatelessWidget {
  const TarjetaSucursalNavi({super.key, required this.negocio});

  static const Color _naviMorado = Color(0xFF5960A1);
  static const Color _naviOscuro = Color(0xFF2B2F5E);
  static const Color _fondoSuave = Color(0xFFEEF0FB);

  final Negocio negocio;

  @override
  Widget build(BuildContext context) {
    return TarjetaBlancaNavi(
      color: _fondoSuave,
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, color: _naviMorado),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  negocio.nombre,
                  style: GoogleFonts.bricolageGrotesque(fontSize: 15, fontWeight: FontWeight.w800, color: _naviOscuro),
                ),
                if (negocio.direccion.isNotEmpty)
                  Text(negocio.direccion, style: GoogleFonts.hankenGrotesk(fontSize: 12.5, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
