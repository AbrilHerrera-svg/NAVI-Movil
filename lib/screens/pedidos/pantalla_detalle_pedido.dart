import 'dart:async';

import 'package:flutter/material.dart';
import 'package:navi/models/negocio.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/services/servicio_negocio.dart';
import 'package:navi/services/servicio_pedidos.dart';
import 'package:navi/widgets/aviso_en_vivo_pedido.dart';
import 'package:navi/widgets/barra_superior_navi.dart';
import 'package:navi/widgets/dialogo_cancelar_pedido.dart';
import 'package:navi/widgets/encabezado_pedido_navi.dart';
import 'package:navi/widgets/linea_tiempo_pedido.dart';
import 'package:navi/widgets/resumen_compra_pedido.dart';
import 'package:navi/widgets/tarjeta_sucursal_navi.dart';
import 'package:navi/widgets/tiempo_estimado_pedido.dart';

/// Seguimiento de un pedido puntual: folio, aviso en vivo según su estado
/// actual y línea de tiempo. Se nutre de lo mismo que la lista de Pedidos
/// (GET /api/orders/mine) pero centrado en un solo pedido; se refresca sola
/// cada 20s para reflejar los cambios que haga el negocio desde el panel.
/// Cada sección vive en su propio widget (lib/widgets/*_pedido*.dart); esta
/// pantalla solo trae los datos y los acomoda.
class PantallaDetallePedido extends StatefulWidget {
  const PantallaDetallePedido({super.key, required this.pedido});

  final Pedido pedido;

  @override
  State<PantallaDetallePedido> createState() => _PantallaDetallePedidoState();
}

class _PantallaDetallePedidoState extends State<PantallaDetallePedido> {
  static const Color _naviMorado = Color(0xFF5960A1);

  final ServicioPedidos _servicioPedidos = ServicioPedidos();
  final ServicioNegocio _servicioNegocio = ServicioNegocio();

  late Pedido _pedido = widget.pedido;
  Negocio? _negocio;
  bool _cancelando = false;
  Timer? _temporizador;

  @override
  void initState() {
    super.initState();
    _cargarNegocio();
    _temporizador = Timer.periodic(const Duration(seconds: 20), (_) => _refrescarPedido());
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  Future<void> _cargarNegocio() async {
    try {
      final negocio = await _servicioNegocio.obtenerNegocio();
      if (!mounted) return;
      setState(() => _negocio = negocio);
    } catch (_) {
      // Sin sucursal no pasa nada: el resto de la pantalla sigue útil.
    }
  }

  Future<void> _refrescarPedido() async {
    try {
      final pedidos = await _servicioPedidos.misPedidos();
      if (!mounted) return;
      final actualizado = pedidos.where((p) => p.id == _pedido.id);
      if (actualizado.isNotEmpty) {
        setState(() => _pedido = actualizado.first);
      }
    } catch (_) {
      // Fallo silencioso: seguimos mostrando el último estado conocido.
    }
  }

  Future<void> _confirmarCancelar() async {
    final confirmar = await mostrarDialogoCancelarPedido(context, _pedido.folio);
    if (!confirmar || !mounted) return;

    setState(() => _cancelando = true);
    try {
      await _servicioPedidos.cancelarPedido(_pedido.id);
      if (!mounted) return;
      await _refrescarPedido();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pedido cancelado')));
    } catch (error) {
      if (!mounted) return;
      final mensaje = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo cancelar: $mensaje')));
    } finally {
      if (mounted) setState(() => _cancelando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final negocio = _negocio;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: BarraSuperiorNavi(
        seccion: 'Seguimiento',
        automaticallyImplyLeading: true,
        actions: [IconButton(onPressed: _refrescarPedido, icon: const Icon(Icons.refresh, color: _naviMorado))],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: RefreshIndicator(
            onRefresh: _refrescarPedido,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (_pedido.estado != 'Cancelado') ...[
                  AvisoEnVivoPedido(pedido: _pedido),
                  const SizedBox(height: 18),
                ],
                EncabezadoPedidoNavi(pedido: _pedido),
                const SizedBox(height: 20),
                TiempoEstimadoPedido(pedido: _pedido),
                const SizedBox(height: 20),
                LineaTiempoPedido(estado: _pedido.estado),
                const SizedBox(height: 20),
                ResumenCompraPedido(pedido: _pedido),
                if (negocio != null && negocio.nombre.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  TarjetaSucursalNavi(negocio: negocio),
                ],
                if (_pedido.estado == 'Nuevo') ...[const SizedBox(height: 24), _construirBotonCancelar()],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirBotonCancelar() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _cancelando ? null : _confirmarCancelar,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _cancelando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.redAccent),
              )
            : const Text('Cancelar pedido'),
      ),
    );
  }
}
