import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/widgets/etiqueta_seccion_navi.dart';
import 'package:navi/widgets/tarjeta_blanca_navi.dart';

/// Tarjeta con la línea de tiempo vertical del pedido (Cobro en caja → En
/// preparación → Listo para recoger → Recogido), o el aviso de cancelado
/// cuando aplica.
class LineaTiempoPedido extends StatelessWidget {
  const LineaTiempoPedido({super.key, required this.estado});

  static const Color _naviMorado = Color(0xFF5960A1);

  static const List<String> _pasos = ['Nuevo', 'En preparación', 'Listo', 'Recogido'];

  static const List<({String titulo, String subtitulo, IconData icono})> _definicion = [
    (titulo: 'Cobro en caja', subtitulo: 'Confirmado y procesado', icono: Icons.point_of_sale_outlined),
    (
      titulo: 'En preparación',
      subtitulo: 'Tu barista está trabajando en tu pedido',
      icono: Icons.coffee_outlined,
    ),
    (
      titulo: '¡Listo para recoger!',
      subtitulo: 'Preséntate en el mostrador con tu folio',
      icono: Icons.shopping_bag_outlined,
    ),
    (
      titulo: 'Recogido y entregado',
      subtitulo: 'Confirmación de entrega del pedido',
      icono: Icons.task_alt_outlined,
    ),
  ];

  final String estado;

  @override
  Widget build(BuildContext context) {
    if (estado == 'Cancelado') {
      return TarjetaBlancaNavi(
        child: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: Colors.redAccent),
            const SizedBox(width: 10),
            Text(
              'Este pedido fue cancelado',
              style: GoogleFonts.bricolageGrotesque(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.redAccent),
            ),
          ],
        ),
      );
    }

    final indiceActual = _pasos.indexOf(estado);

    return TarjetaBlancaNavi(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EtiquetaSeccionNavi(texto: 'ESTADO DE LA ORDEN'),
          const SizedBox(height: 12),
          for (var i = 0; i < _definicion.length; i++)
            _FilaPaso(
              paso: _definicion[i],
              completado: i < indiceActual,
              actual: i == indiceActual,
              esUltimo: i == _definicion.length - 1,
            ),
        ],
      ),
    );
  }
}

class _FilaPaso extends StatelessWidget {
  const _FilaPaso({required this.paso, required this.completado, required this.actual, required this.esUltimo});

  final ({String titulo, String subtitulo, IconData icono}) paso;
  final bool completado;
  final bool actual;
  final bool esUltimo;

  @override
  Widget build(BuildContext context) {
    final activo = completado || actual;
    const colorActivo = LineaTiempoPedido._naviMorado;
    final color = activo ? colorActivo : Colors.black26;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activo ? colorActivo.withValues(alpha: actual ? 1 : 0.15) : Colors.black12,
                ),
                child: Icon(completado ? Icons.check : paso.icono, size: 17, color: actual ? Colors.white : color),
              ),
              if (!esUltimo)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: completado ? colorActivo : Colors.black12,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paso.titulo,
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: activo ? const Color(0xFF2B2F5E) : Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    actual ? paso.subtitulo : (completado ? 'Completado' : 'Pendiente'),
                    style: GoogleFonts.hankenGrotesk(
                      fontSize: 12.5,
                      fontWeight: actual ? FontWeight.w600 : FontWeight.w500,
                      color: activo ? Colors.black54 : Colors.black38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
