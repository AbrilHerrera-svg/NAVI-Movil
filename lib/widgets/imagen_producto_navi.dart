import 'package:flutter/material.dart';
import 'package:navi/models/producto.dart';

class ImagenProductoNavi extends StatelessWidget {
  final Producto producto;
  final double? width;
  final double? height;
  final double iconSize;
  final Color iconColor;
  final Color backgroundColor;
  final BorderRadius borderRadius;

  const ImagenProductoNavi({
    super.key,
    required this.producto,
    this.width,
    this.height,
    this.iconSize = 32,
    this.iconColor = const Color(0xFF5960A1),
    this.backgroundColor = const Color(0xFFEEF0FB),
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  Widget build(BuildContext context) {
    final url = producto.imagenUrl.trim();
    final tieneImagen = url.isNotEmpty;

    Widget fallbackIcono() => Center(
          child: Icon(producto.icono, size: iconSize, color: iconColor),
        );

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        color: backgroundColor,
        child: tieneImagen
            ? Image.network(
                url,
                fit: BoxFit.cover,
                width: width,
                height: height,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: iconColor,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => fallbackIcono(),
              )
            : fallbackIcono(),
      ),
    );
  }
}