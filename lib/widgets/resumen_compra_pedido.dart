import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/widgets/tarjeta_blanca_navi.dart';

/// Tarjeta expandible con los productos del pedido (parseados de
/// productsSummary) y su total; colapsada o abierta según se toque.
class ResumenCompraPedido extends StatefulWidget {
  const ResumenCompraPedido({super.key, required this.pedido, this.abiertoInicialmente = true});

  final Pedido pedido;
  final bool abiertoInicialmente;

  @override
  State<ResumenCompraPedido> createState() => _ResumenCompraPedidoState();
}

class _ResumenCompraPedidoState extends State<ResumenCompraPedido> {
  static const Color _naviMorado = Color(0xFF5960A1);
  static const Color _naviOscuro = Color(0xFF2B2F5E);

  late bool _abierto = widget.abiertoInicialmente;

  List<String> get _items =>
      widget.pedido.resumenProductos.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return TarjetaBlancaNavi(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _abierto = !_abierto),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resumen de tu compra',
                          style: GoogleFonts.bricolageGrotesque(fontSize: 16, fontWeight: FontWeight.w800, color: _naviOscuro),
                        ),
                        Text(
                          items.isEmpty
                              ? 'Sin detalle de productos'
                              : '${items.length} ${items.length == 1 ? 'artículo' : 'artículos'} seleccionados',
                          style: GoogleFonts.hankenGrotesk(fontSize: 12.5, color: Colors.black45),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${widget.pedido.total.toStringAsFixed(2)}',
                    style: GoogleFonts.bricolageGrotesque(fontSize: 18, fontWeight: FontWeight.w800, color: _naviMorado),
                  ),
                  const SizedBox(width: 6),
                  Icon(_abierto ? Icons.expand_less : Icons.expand_more, color: Colors.black45),
                ],
              ),
            ),
          ),
          if (_abierto && items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 5, color: Colors.black38),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(item, style: GoogleFonts.hankenGrotesk(fontSize: 13.5, color: Colors.black87)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
