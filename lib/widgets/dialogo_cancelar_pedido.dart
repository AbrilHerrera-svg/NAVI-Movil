import 'package:flutter/material.dart';

/// Confirmación antes de cancelar un pedido, compartida por la lista de
/// Pedidos y su pantalla de detalle (el backend solo cancela mientras el
/// pedido siga en estado "Nuevo").
Future<bool> mostrarDialogoCancelarPedido(BuildContext context, String folio) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Cancelar pedido?'),
      content: Text(
        'Se cancelará ${folio.isEmpty ? 'el pedido' : 'el pedido $folio'}. Esta acción no se puede deshacer.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí, cancelar')),
      ],
    ),
  );
  return confirmar ?? false;
}
