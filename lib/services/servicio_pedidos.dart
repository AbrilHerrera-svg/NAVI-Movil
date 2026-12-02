import 'package:navi/models/item.carrito.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/services/servicio_api.dart';

/// Crea pedidos reales en NAVI-web (POST /api/orders, origin "App"): el
/// mismo endpoint y colección "orders" que usa el panel de administración,
/// así el pedido aparece ahí para que el negocio lo prepare y cobre.
class ServicioPedidos {
  final ServicioApi _api = ServicioApi();

  Future<Pedido> crearPedido({
    required List<ItemCarrito> items,
    required double total,
    required String metodoPago,
    String? nombreCliente,
  }) async {
    final ahora = DateTime.now();
    final horaRecibido =
        '${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}';

    final resumen = items
        .map((item) => '${item.producto.nombre} x${item.cantidad}')
        .join(', ');

    final respuesta = await _api.post('/api/orders', {
      'origin': 'App',
      'receivedTime': horaRecibido,
      'dueTime': 'Por definir',
      if (nombreCliente != null && nombreCliente.isNotEmpty)
        'customerName': nombreCliente,
      'productsSummary': resumen,
      'total': total,
      'paymentMethod': metodoPago,
      'cart': items.map(_carritoItemAJson).toList(),
    });

    return Pedido.fromJson(respuesta as Map<String, dynamic>);
  }

  // El backend recalcula el total desde este carrito (nunca confía en el que
  // manda el cliente), así que el precio base de cada producto y de cada
  // opción de modificador debe coincidir con lo que haya en Firestore.
  static const _codigoTamanio = {'Mediano': 'MED', 'Grande': 'GDE'};

  Map<String, dynamic> _carritoItemAJson(ItemCarrito item) {
    final precioBase = item.tamanio != null
        ? (item.producto.tamanios[item.tamanio] ?? item.producto.precio)
        : item.producto.precio;

    return {
      'product': {
        'id': item.producto.id,
        'name': item.producto.nombre,
        'categoryLabel': item.producto.categoria,
        'price': precioBase,
        if (item.tamanio != null && _codigoTamanio.containsKey(item.tamanio))
          'size': _codigoTamanio[item.tamanio],
      },
      'quantity': item.cantidad,
      'extras': const [],
      'modifiers': item.extras
          .map(
            (opcion) => {
              'groupId': opcion.groupId,
              'optionId': opcion.id,
              'name': opcion.name,
              'price': opcion.extraPrice,
            },
          )
          .toList(),
    };
  }

  /// Pedidos del cliente que inició sesión (GET /api/orders/mine), filtrados
  /// en el backend por su propio uid. El folio es secuencial ("#104"), así
  /// que ordenar por su número da los más recientes primero sin depender
  /// del orden de Firestore.
  Future<List<Pedido>> misPedidos() async {
    final respuesta = await _api.get('/api/orders/mine');
    final lista = (respuesta as List).cast<Map<String, dynamic>>();
    final pedidos = lista.map(Pedido.fromJson).toList();
    pedidos.sort(
      (a, b) => _numeroFolio(b.folio).compareTo(_numeroFolio(a.folio)),
    );
    return pedidos;
  }

  int _numeroFolio(String folio) =>
      int.tryParse(folio.replaceAll('#', '')) ?? 0;

  /// Cancela un pedido propio (DELETE /api/orders/:id). El backend solo lo
  /// permite mientras el pedido siga en estado "Nuevo" y sea del cliente
  /// que llama.
  Future<void> cancelarPedido(String id) async {
    await _api.delete('/api/orders/$id');
  }
}
