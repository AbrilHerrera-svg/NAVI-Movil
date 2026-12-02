import 'package:flutter/material.dart';

/// Tarjeta base (fondo + esquinas redondeadas + sombra suave) reutilizada por
/// las secciones de una pantalla de detalle (tiempo estimado, línea de
/// tiempo, resumen de compra, sucursal), en vez de repetir el mismo
/// BoxDecoration en cada una.
class TarjetaBlancaNavi extends StatelessWidget {
  const TarjetaBlancaNavi({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = Colors.white,
  });

  static const Color naviMorado = Color(0xFF5960A1);

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: color == Colors.white
            ? [BoxShadow(color: naviMorado.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 6))]
            : null,
      ),
      child: child,
    );
  }
}
