import 'package:navi/models/modificador_producto.dart';
import 'package:navi/models/producto.dart';

class ItemCarrito {
  final Producto producto;
  final String? tamanio;
  final String? notas;
  final List<OpcionExtra> extras;
  final double precioUnitario;
  int cantidad;

  ItemCarrito({
    required this.producto,
    this.tamanio,
    this.notas,
    this.extras = const [],
    double? precioUnitario,
    this.cantidad = 1,
  }) : precioUnitario = (precioUnitario ?? producto.precio) +
            extras.fold(0.0, (suma, e) => suma + e.extraPrice);

  double get subtotal => precioUnitario * cantidad;

  String get resumenExtras => extras.map((e) => e.name).join(', ');

  String get claveUnica {
    final idsExtras = extras.map((e) => e.id).toList()..sort();
    return '${producto.nombre}|${tamanio ?? ''}|${notas ?? ''}|${idsExtras.join(',')}';
  }
}