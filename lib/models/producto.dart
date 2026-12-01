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
}

