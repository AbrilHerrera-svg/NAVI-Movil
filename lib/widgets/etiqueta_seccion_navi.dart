import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Texto pequeño en mayúsculas usado como título de sección dentro de una
/// tarjeta ("TIEMPO ESTIMADO", "ESTADO DE LA ORDEN", etc.).
class EtiquetaSeccionNavi extends StatelessWidget {
  const EtiquetaSeccionNavi({super.key, required this.texto, this.color = Colors.black45});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: GoogleFonts.hankenGrotesk(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
        color: color,
      ),
    );
  }
}
