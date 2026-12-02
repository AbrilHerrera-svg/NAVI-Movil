import 'package:flutter/material.dart';

class Producto {
  final String nombre;
  final double precio;
  final IconData icono;
  final String categoria;
  final String descripcion;
  final String etiqueta;

  /// Precios por tamaño (ej. {'Chico': 25.0, 'Mediano': 30.0, 'Grande': 35.0}).
  /// Viene de los campos priceSingle/priceMed/priceGde del backend. Si tiene
  /// más de una entrada, la pantalla de detalle debe dejar elegir el tamaño.
  final Map<String, double> tamanios;

  const Producto(
    this.nombre,
    this.precio,
    this.icono,
    this.categoria, {
    this.descripcion = '',
    this.etiqueta = '',
    this.tamanios = const {},
  });

  bool get tieneVariosTamanios => tamanios.length > 1;

  /// Convierte un renglón de GET /api/menu (colección "menuItems") a
  /// Producto. priceSingle/priceMed/priceGde se mapean a "Chico"/"Mediano"/
  /// "Grande": "Chico" cuando es el único precio, o los tres cuando hay más
  /// de uno con valor > 0.
  factory Producto.fromJson(Map<String, dynamic> json) {
    final categoria = (json['category'] as String?)?.trim() ?? 'General';
    final prepTime = json['prepTime'] as String?;
    final tamanios = _tamaniosDesdeJson(json);
    final precioBase = tamanios.values.isNotEmpty ? tamanios.values.first : 0.0;

    return Producto(
      json['name'] as String? ?? 'Producto',
      precioBase,
      _iconoParaCategoria(categoria),
      categoria,
      descripcion: prepTime == null || prepTime.isEmpty
          ? ''
          : 'Listo en $prepTime',
      tamanios: tamanios,
    );
  }

  static Map<String, double> _tamaniosDesdeJson(Map<String, dynamic> json) {
    final single = ((json['priceSingle'] as num?) ?? 0).toDouble();
    final med = ((json['priceMed'] as num?) ?? 0).toDouble();
    final gde = ((json['priceGde'] as num?) ?? 0).toDouble();

    final tamanios = <String, double>{};
    if (single > 0) tamanios['Chico'] = single;
    if (med > 0) tamanios['Mediano'] = med;
    if (gde > 0) tamanios['Grande'] = gde;
    return tamanios;
  }

  static IconData _iconoParaCategoria(String categoria) {
    final c = categoria.toLowerCase();
    if (c.contains('café') || c.contains('cafe') || c.contains('coffee')) {
      return Icons.coffee;
    }
    if (c.contains('frappé') ||
        c.contains('frappe') ||
        c.contains('frío') ||
        c.contains('cold')) {
      return Icons.icecream_outlined;
    }
    if (c.contains('pan') || c.contains('bread') || c.contains('bakery')) {
      return Icons.bakery_dining;
    }
    if (c.contains('postre') || c.contains('dessert') || c.contains('cake')) {
      return Icons.cake_outlined;
    }
    if (c.contains('bebida') || c.contains('drink')) {
      return Icons.local_drink_outlined;
    }
    return Icons.restaurant_menu;
  }
}
