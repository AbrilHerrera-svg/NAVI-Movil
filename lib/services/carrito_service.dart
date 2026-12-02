import 'package:flutter/material.dart';
import 'package:navi/models/item.carrito.dart';
import 'package:navi/models/modificador_producto.dart';
import 'package:navi/models/producto.dart';

class CarritoService extends ChangeNotifier {
  static final CarritoService _instancia = CarritoService._interno();

  factory CarritoService() => _instancia;

  CarritoService._interno();

  final List<ItemCarrito> _items = [];

  List<ItemCarrito> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (suma, item) => suma + item.cantidad);

  double get totalPrecio => _items.fold(0.0, (suma, item) => suma + item.subtotal);

  String? _normalizarNotas(String? notas) {
    final limpia = notas?.trim();
    return (limpia == null || limpia.isEmpty) ? null : limpia;
  }

  void agregar(
    Producto producto, {
    int cantidad = 1,
    String? tamanio,
    String? notas,
    List<OpcionExtra> extras = const [],
  }) {
    final notaNormalizada = _normalizarNotas(notas);
    final precioBase = tamanio != null ? producto.tamanios[tamanio] : null;
    final nuevoItem = ItemCarrito(
      producto: producto,
      tamanio: tamanio,
      notas: notaNormalizada,
      extras: List.unmodifiable(extras),
      precioUnitario: precioBase,
      cantidad: cantidad,
    );

    final index = _items.indexWhere((item) => item.claveUnica == nuevoItem.claveUnica);

    if (index >= 0) {
      _items[index].cantidad += cantidad;
    } else {
      _items.add(nuevoItem);
    }
    notifyListeners();
  }

  void quitar(ItemCarrito itemObjetivo) {
    final index = _items.indexWhere((item) => item.claveUnica == itemObjetivo.claveUnica);
    if (index < 0) return;

    if (_items[index].cantidad > 1) {
      _items[index].cantidad--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void limpiar() {
    _items.clear();
    notifyListeners();
  }
}