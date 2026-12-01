import 'package:navi/models/producto.dart';

class ItemCarrito {
  final Producto producto;
  final String? tamanio;
  final double precioUnitario;
  int cantidad;

  ItemCarrito({
    required this.producto,
    this.tamanio,
    double? precioUnitario,
    this.cantidad = 1,
  }) : precioUnitario = precioUnitario ?? producto.precio;

  double get subtotal => precioUnitario * cantidad;
}
