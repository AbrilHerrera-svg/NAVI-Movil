import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/pedido.dart';
import 'package:navi/screens/auth/pantalla_inicio_sesion.dart';
import 'package:navi/screens/main_screen.dart';
import 'package:navi/services/servicio_autenticacion.dart';
import 'package:navi/services/servicio_pedidos.dart';
import 'package:navi/widgets/barra_superior_navi.dart';
import 'package:navi/widgets/campo_etiquetado_navi.dart';
import 'package:navi/widgets/estado_vacio_navi.dart';
import 'package:navi/widgets/tarjeta_pedido_navi.dart';

const _morado = Color(0xFF5960A1);
const _cafe = Color(0xFFAC8572);
const _oscuro = Color(0xFF2B2F5E);
const _crema = Color(0xFFF3E8E1);
const _suave = Color(0xFFEEF0FB);
const _lila = Color(0xFFE3E5F7);

TextStyle _hanken(double size, FontWeight peso, Color color, {double? espaciado}) =>
    GoogleFonts.hankenGrotesk(fontSize: size, fontWeight: peso, color: color, letterSpacing: espaciado);

TextStyle _bricolage(double size, Color color, {double espaciado = -0.5}) =>
    GoogleFonts.bricolageGrotesque(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: espaciado, height: 1.1, color: color);

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final ServicioAutenticacion _servicioAuth = ServicioAutenticacion();
  final ServicioPedidos _servicioPedidos = ServicioPedidos();

  bool _cargando = true;
  String? _error;
  PerfilNavi? _perfil;
  List<Pedido> _pedidosRecientes = [];

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  String _mensaje(Object error) => error.toString().replaceFirst('Exception: ', '');

  void _aviso(String texto) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _cargarTodo() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final perfil = await _servicioAuth.obtenerPerfil();
      List<Pedido> pedidos = [];
      try {
        pedidos = (await _servicioPedidos.misPedidos()).take(3).toList();
      } catch (_) {
        // El historial es secundario; si falla, el resto del perfil se muestra igual.
      }
      if (!mounted) return;
      setState(() {
        _perfil = perfil;
        _pedidosRecientes = pedidos;
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _mensaje(error);
        _cargando = false;
      });
    }
  }

  Future<bool> _confirmar(String titulo, Widget contenido, String boton) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(titulo, style: _bricolage(24, _oscuro, espaciado: -0.6)),
        content: contenido,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: _morado),
            child: Text(boton),
          ),
        ],
      ),
    );
    return respuesta == true && mounted;
  }

  Future<void> _editarInformacion() async {
    final perfil = _perfil;
    if (perfil == null) return;

    final nombre = TextEditingController(text: perfil.name);
    final telefono = TextEditingController(text: perfil.phone);

    final guardar = await _confirmar(
      'Editar información',
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CampoEtiquetadoNavi(etiqueta: 'Nombre', textoGuia: 'Tu nombre', icono: Icons.person_outline, controller: nombre),
          const SizedBox(height: 16),
          CampoEtiquetadoNavi(
            etiqueta: 'Teléfono',
            textoGuia: 'Tu teléfono',
            icono: Icons.phone_outlined,
            controller: telefono,
            tipoTeclado: TextInputType.phone,
          ),
        ],
      ),
      'Guardar',
    );
    if (!guardar) return;

    try {
      final actualizado = await _servicioAuth.actualizarPerfil(nombre: nombre.text.trim(), telefono: telefono.text.trim());
      if (!mounted) return;
      setState(() => _perfil = actualizado);
      _aviso('Información actualizada');
    } catch (error) {
      if (mounted) _aviso('No se pudo actualizar: ${_mensaje(error)}');
    }
  }

  Future<void> _cambiarContrasena() async {
    final perfil = _perfil;
    if (perfil == null) return;

    final confirmar = await _confirmar(
      'Cambiar contraseña',
      Text('Te enviaremos un correo a ${perfil.email} con instrucciones para cambiar tu contraseña.'),
      'Enviar correo',
    );
    if (!confirmar) return;

    try {
      await _servicioAuth.enviarCorreoDeRecuperacion(perfil.email);
      if (mounted) _aviso('Revisa tu correo para continuar');
    } catch (error) {
      if (mounted) _aviso('No se pudo enviar el correo: ${_mensaje(error)}');
    }
  }

  Future<void> _cerrarSesion() async {
    if (!await _confirmar('Cerrar sesión', const Text('¿Seguro que quieres cerrar tu sesión?'), 'Cerrar sesión')) return;

    await _servicioAuth.cerrarSesion();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PantallaInicioSesion()),
      (route) => false,
    );
  }

  void _verPedidos() => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen(indiceInicial: 2)),
        (route) => false,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: const BarraSuperiorNavi(seccion: 'Perfil'),
      body: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: _construirContenido()),
      ),
    );
  }

  Widget _construirContenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator(color: _morado));

    final perfil = _perfil;
    if (_error != null || perfil == null) {
      return EstadoVacioNavi(
        icono: Icons.wifi_off,
        titulo: _error != null && (_error!.contains('No autorizado') || _error!.contains('Token'))
            ? 'Inicia sesión para ver tu perfil'
            : 'No se pudo cargar tu perfil',
        subtitulo: _error,
        accion: OutlinedButton(onPressed: _cargarTodo, child: const Text('Reintentar')),
      );
    }

    return RefreshIndicator(
      color: _morado,
      onRefresh: _cargarTodo,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text('MI ESPACIO', style: _hanken(12, FontWeight.w800, _cafe, espaciado: 2.4)),
          Text('Tu perfil', style: _bricolage(44, _oscuro, espaciado: -1.5)),
          const SizedBox(height: 4),
          Text('Tus datos y tus pedidos recientes', style: _hanken(14, FontWeight.w500, Colors.black45)),
          const SizedBox(height: 18),
          _TarjetaPerfil(perfil: perfil, onEditar: _editarInformacion),
          const SizedBox(height: 16),
          const _TarjetaExplorer(),
          const SizedBox(height: 28),
          _titulo('DATOS', 'Mi cuenta'),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE6E8F4)),
              boxShadow: [BoxShadow(color: _morado.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Material(
              color: Colors.white,
              child: Column(
              children: [
                _FilaCuenta(icono: Icons.person_outline_rounded, etiqueta: 'Nombre', valor: perfil.name),
                const _Separador(),
                _FilaCuenta(icono: Icons.mail_outline_rounded, etiqueta: 'Correo', valor: perfil.email),
                const _Separador(),
                _FilaCuenta(
                  icono: Icons.phone_outlined,
                  etiqueta: 'Teléfono',
                  valor: perfil.phone.isEmpty ? 'Sin registrar' : perfil.phone,
                  atenuado: perfil.phone.isEmpty,
                ),
                const _Separador(),
                _FilaCuenta(
                  icono: Icons.lock_outline_rounded,
                  etiqueta: 'Contraseña',
                  valor: 'Cambiar contraseña',
                  onTap: _cambiarContrasena,
                ),
              ],
            )),
          ),
          const SizedBox(height: 28),
          _titulo('ACTIVIDAD', 'Historial de pedidos'),
          if (_pedidosRecientes.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: _suave, borderRadius: BorderRadius.circular(22)),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 28, color: _morado),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Todavía no tienes pedidos. El primero aparecerá aquí.',
                      style: _hanken(13.5, FontWeight.w600, Colors.black54),
                    ),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < _pedidosRecientes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: TarjetaPedidoNavi(pedido: _pedidosRecientes[i], variante: i),
              ),
          const SizedBox(height: 14),
          _boton('Ver todos mis pedidos', Icons.arrow_forward_rounded, _morado, _verPedidos),
          const SizedBox(height: 14),
          _boton('Cerrar sesión', Icons.logout_rounded, const Color(0xFFD8554E), _cerrarSesion),
        ],
      ),
    );
  }

  Widget _titulo(String etiqueta, String titulo) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: _hanken(11, FontWeight.w800, _cafe, espaciado: 2)),
            Text(titulo, style: _bricolage(26, _oscuro, espaciado: -0.8)),
          ],
        ),
      );

  Widget _boton(String texto, IconData icono, Color color, VoidCallback onPressed) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icono, size: 20),
          label: Text(texto, style: _hanken(14.5, FontWeight.w800, color)),
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            backgroundColor: color.withValues(alpha: 0.07),
            side: BorderSide(color: color.withValues(alpha: 0.3)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}

/// Tarjeta principal: misma familia visual que las tarjetas de pedido.
class _TarjetaPerfil extends StatelessWidget {
  const _TarjetaPerfil({required this.perfil, required this.onEditar});

  final PerfilNavi perfil;
  final VoidCallback onEditar;

  Widget _circulo(double tamano, Color color) =>
      Container(width: tamano, height: tamano, decoration: BoxDecoration(shape: BoxShape.circle, color: color));

  @override
  Widget build(BuildContext context) {
    final inicial = perfil.name.isNotEmpty ? perfil.name[0].toUpperCase() : '?';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _morado,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: _morado.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          Positioned(right: -34, top: -34, child: _circulo(140, Colors.white.withValues(alpha: 0.08))),
          Positioned(right: 46, bottom: -46, child: _circulo(100, _cafe.withValues(alpha: 0.28))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _crema,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 3),
                      ),
                      child: Text(inicial, style: _bricolage(34, _morado)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: _lila, width: 1.2)),
                            child: Text(
                              (perfil.role.isEmpty ? 'CLIENTE' : perfil.role).toUpperCase(),
                              style: _hanken(11, FontWeight.w700, _lila, espaciado: 0.6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(perfil.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: _bricolage(26, Colors.white, espaciado: -0.6)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.mail_outline_rounded, size: 16, color: _lila),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(perfil.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: _hanken(13.5, FontWeight.w500, _lila)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text('Editar información', style: _hanken(13.5, FontWeight.w800, _morado)),
                  style: FilledButton.styleFrom(
                    backgroundColor: _crema,
                    foregroundColor: _morado,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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

/// Navi Explorer en la variante crema de la paleta de tarjetas.
class _TarjetaExplorer extends StatelessWidget {
  const _TarjetaExplorer();

  static const Color _cafeTexto = Color(0xFF7A5C4B);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _crema, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_morado, _oscuro]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.auto_awesome, color: _crema, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Navi Explorer', style: _bricolage(20, _oscuro, espaciado: -0.4)),
                const SizedBox(height: 2),
                Text('Acumula puntos con cada compra', style: _hanken(12.5, FontWeight.w500, _cafeTexto)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: _cafe, width: 1.2)),
            child: Text('Próximamente', style: _hanken(11, FontWeight.w700, _cafeTexto)),
          ),
        ],
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) => const Divider(height: 1, indent: 70, color: _suave);
}

class _FilaCuenta extends StatelessWidget {
  const _FilaCuenta({required this.icono, required this.etiqueta, required this.valor, this.atenuado = false, this.onTap});

  final IconData icono;
  final String etiqueta;
  final String valor;
  final bool atenuado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final esAccion = onTap != null;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: _suave, borderRadius: BorderRadius.circular(13)),
              child: Icon(icono, size: 20, color: _morado),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etiqueta, style: _hanken(12, FontWeight.w600, Colors.black45)),
                  Text(
                    valor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _hanken(15, esAccion ? FontWeight.w800 : FontWeight.w600, esAccion ? _morado : (atenuado ? Colors.black38 : _oscuro)),
                  ),
                ],
              ),
            ),
            if (esAccion) const Icon(Icons.chevron_right_rounded, size: 22, color: _morado),
          ],
        ),
      ),
    );
  }
}