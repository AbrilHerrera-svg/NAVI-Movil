import 'package:flutter/material.dart';
import 'package:navi/models/producto.dart';
import 'package:navi/services/carrito_service.dart';
import 'package:navi/widgets/boton_primario_navi.dart';
import 'package:navi/widgets/imagen_producto_navi.dart';
import 'package:navi/widgets/insignia_navi.dart';
import 'package:navi/widgets/selector_cantidad_navi.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;

  const DetalleProductoScreen({super.key, required this.producto});

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  static const Color naviMorado = Color(0xFF5960A1);
  static const Color fondoSuave = Color(0xFFEEF0FB);

  int _cantidad = 1;
  String? _tamanioSeleccionado;

  @override
  void initState() {
    super.initState();
    if (widget.producto.tamanios.isNotEmpty) {
      _tamanioSeleccionado = widget.producto.tamanios.keys.first;
    }
  }

  void _cambiarCantidad(int delta) {
    setState(() => _cantidad = (_cantidad + delta).clamp(1, 20));
  }

  double get _precioUnitario {
    final producto = widget.producto;
    if (_tamanioSeleccionado != null) {
      return producto.tamanios[_tamanioSeleccionado] ?? producto.precio;
    }
    return producto.precio;
  }

  @override
  Widget build(BuildContext context) {
    final producto = widget.producto;
    final total = _precioUnitario * _cantidad;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ImagenProductoNavi(
                            producto: producto,
                            height: 240,
                            width: double.infinity,
                            iconSize: 96,
                            iconColor: naviMorado,
                            backgroundColor: fondoSuave,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(24),
                            ),
                          ),
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: InkWell(
                                onTap: () => Navigator.pop(context),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    shape: BoxShape.circle,
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x1F000000),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.arrow_back, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (producto.etiqueta.isNotEmpty) ...[
                              InsigniaNavi(texto: producto.etiqueta),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              producto.nombre,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              producto.categoria,
                              style: const TextStyle(fontSize: 13, color: naviMorado, fontWeight: FontWeight.w600),
                            ),
                            if (producto.descripcion.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                producto.descripcion,
                                style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                              ),
                            ],
                            if (producto.tieneVariosTamanios) ...[
                              const SizedBox(height: 20),
                              const Text('Tamaño', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: producto.tamanios.entries.map((entry) {
                                  final seleccionado = entry.key == _tamanioSeleccionado;
                                  return InkWell(
                                    onTap: () => setState(() => _tamanioSeleccionado = entry.key),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: seleccionado ? naviMorado : fondoSuave,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            entry.key,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: seleccionado ? Colors.white : naviMorado,
                                            ),
                                          ),
                                          Text(
                                            '\$${entry.value.toStringAsFixed(2)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: seleccionado ? Colors.white70 : Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                            const SizedBox(height: 20),
                            const Divider(height: 1),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Cantidad', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                SelectorCantidadNavi(
                                  cantidad: _cantidad,
                                  onDecrementar: () => _cambiarCantidad(-1),
                                  onIncrementar: () => _cambiarCantidad(1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Color(0x1A5960A1), blurRadius: 12, offset: Offset(0, -2))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total', style: TextStyle(fontSize: 12, color: Colors.black54)),
                            Text(
                              '\$${total.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: naviMorado, fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: BotonPrimarioNavi(
                          texto: 'Agregar al carrito',
                          cargando: false,
                          onPressed: () {
                            CarritoService().agregar(
                              producto,
                              cantidad: _cantidad,
                              tamanio: _tamanioSeleccionado,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${producto.nombre} agregado al carrito')),
                            );
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}