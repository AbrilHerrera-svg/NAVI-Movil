import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/modificador_producto.dart';
import 'package:navi/models/producto.dart';
import 'package:navi/screens/perfil/perfil_screen.dart';
import 'package:navi/services/carrito_service.dart';
import 'package:navi/services/servicio_modificadores.dart';
import 'package:navi/widgets/barra_superior_navi.dart';
import 'package:navi/widgets/imagen_producto_navi.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;

  const DetalleProductoScreen({super.key, required this.producto});

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  static const Color naviMorado = Color(0xFF5960A1);
  static const Color naviOscuro = Color(0xFF2B2F5E);
  static const Color fondoPantalla = Color(0xFFFAF8FF);
  static const Color fondoSuave = Color(0xFFEEF0FB);

  final _notasController = TextEditingController();
  final ServicioModificadores _servicioModificadores = ServicioModificadores();

  int _cantidad = 1;
  String? _tamanioSeleccionado;
  bool _esFavorito = false;
  List<ModificadorProducto> _modificadores = [];
  bool _cargandoExtras = true;
  String? _errorExtras;

  // Mapa: idDelGrupo -> lista de OpcionExtra elegidas
  final Map<String, List<OpcionExtra>> _seleccionExtras = {};

  @override
  void initState() {
    super.initState();
    if (widget.producto.tamanios.isNotEmpty) {
      _tamanioSeleccionado = widget.producto.tamanios.keys.first;
    }
    _cargarModificadores();
  }

  Future<void> _cargarModificadores() async {
    setState(() {
      _cargandoExtras = true;
      _errorExtras = null;
    });

    try {
      debugPrint('🔎 Abriendo producto "${widget.producto.nombre}" | Categoría: "${widget.producto.categoria}"');
      final mods = await _servicioModificadores.obtenerPorCategoria(widget.producto.categoria);

      if (!mounted) return;
      setState(() {
        _modificadores = mods;
        // Preseleccionar la primera opción en grupos requeridos de selección única
        for (final mod in mods) {
          if (mod.requiredField && !mod.multipleSelection && mod.options.isNotEmpty) {
            _seleccionExtras[mod.id] = [mod.options.first];
          }
        }
        _cargandoExtras = false;
      });
    } catch (e, stack) {
      debugPrint('❌ ERROR FIRESTORE EN DETALLE PRODUCTO: $e');
      debugPrint('$stack');
      if (!mounted) return;
      setState(() {
        _errorExtras = e.toString();
        _cargandoExtras = false;
      });
    }
  }

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  void _cambiarCantidad(int delta) {
    setState(() => _cantidad = (_cantidad + delta).clamp(1, 20));
  }

  void _alternarOpcion(ModificadorProducto grupo, OpcionExtra opcion) {
    setState(() {
      final actuales = List<OpcionExtra>.from(_seleccionExtras[grupo.id] ?? []);
      final yaEsta = actuales.any((o) => o.id == opcion.id);

      if (grupo.multipleSelection) {
        if (yaEsta) {
          actuales.removeWhere((o) => o.id == opcion.id);
        } else {
          actuales.add(opcion);
        }
      } else {
        if (grupo.requiredField) {
          actuales
            ..clear()
            ..add(opcion);
        } else {
          actuales.clear();
          if (!yaEsta) actuales.add(opcion);
        }
      }
      _seleccionExtras[grupo.id] = actuales;
    });
  }

  List<OpcionExtra> get _todasLasOpcionesElegidas =>
      _seleccionExtras.values.expand((lista) => lista).toList();

  double get _precioUnitario {
    final producto = widget.producto;
    final base = _tamanioSeleccionado != null
        ? (producto.tamanios[_tamanioSeleccionado] ?? producto.precio)
        : producto.precio;
    final sumaExtras = _todasLasOpcionesElegidas.fold(0.0, (s, e) => s + e.extraPrice);
    return base + sumaExtras;
  }

  @override
  Widget build(BuildContext context) {
    final producto = widget.producto;
    final total = _precioUnitario * _cantidad;

    return Scaffold(
      backgroundColor: fondoPantalla,
      appBar: BarraSuperiorNavi(
        seccion: 'Personalizar Producto',
        automaticallyImplyLeading: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PerfilScreen()),
            ),
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: naviMorado,
              child: Icon(Icons.person, color: Colors.white, size: 16),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fila superior de botones circulares: Cerrar (X) + Favorito y Compartir
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _BotonCircularFlotante(
                            icono: Icons.close_rounded,
                            onTap: () => Navigator.pop(context),
                          ),
                          Row(
                            children: [
                              _BotonCircularFlotante(
                                icono: _esFavorito ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                colorIcono: _esFavorito ? Colors.redAccent : naviOscuro,
                                onTap: () => setState(() => _esFavorito = !_esFavorito),
                              ),
                              const SizedBox(width: 8),
                              _BotonCircularFlotante(
                                icono: Icons.share_outlined,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Compartiendo ${producto.nombre}')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Tarjeta de foto principal con insignia "Popular"
                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x142B2F5E),
                                  blurRadius: 14,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ImagenProductoNavi(
                              producto: producto,
                              height: 230,
                              width: double.infinity,
                              iconSize: 88,
                              iconColor: naviMorado,
                              backgroundColor: fondoSuave,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: naviMorado,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x26000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    producto.etiqueta.isNotEmpty ? producto.etiqueta : 'Popular',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Nombre a la izquierda + Precio morado a la derecha
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              producto.nombre,
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                height: 1.08,
                                color: naviOscuro,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '\$${_precioUnitario.toStringAsFixed(2)}',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: naviMorado,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        producto.descripcion.isNotEmpty
                            ? producto.descripcion
                            : producto.categoria,
                        style: GoogleFonts.hankenGrotesk(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                          height: 1.35,
                        ),
                      ),

                      // Selector de tamaños si el producto tiene varios
                      if (producto.tieneVariosTamanios) ...[
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tamaño',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: naviOscuro,
                              ),
                            ),
                            const _BadgeRequerido(texto: 'Requerido'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: producto.tamanios.entries.map((entry) {
                            final seleccionado = entry.key == _tamanioSeleccionado;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: entry.key == producto.tamanios.keys.last ? 0 : 8,
                                ),
                                child: InkWell(
                                  onTap: () => setState(() => _tamanioSeleccionado = entry.key),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: seleccionado ? fondoSuave : Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: seleccionado ? naviMorado : const Color(0xFFE6E8F2),
                                        width: seleccionado ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          entry.key,
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: seleccionado ? naviMorado : naviOscuro,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '\$${entry.value.toStringAsFixed(2)}',
                                          style: GoogleFonts.hankenGrotesk(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Grupos de personalización (Tipo de Leche, Nivel de Dulzor, Extras...)
                      if (_cargandoExtras) ...[
                        const SizedBox(height: 22),
                        const LinearProgressIndicator(
                          color: naviMorado,
                          backgroundColor: fondoSuave,
                          minHeight: 3,
                        ),
                      ] else if (_errorExtras != null) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            'No se pudieron cargar los extras: $_errorExtras',
                            style: GoogleFonts.hankenGrotesk(fontSize: 12, color: Colors.red.shade800),
                          ),
                        ),
                      ] else
                        for (final grupo in _modificadores) ...[
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                grupo.name,
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: naviOscuro,
                                ),
                              ),
                              if (grupo.requiredField)
                                const _BadgeRequerido(texto: 'Requerido'),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Estilo 1: Selección única -> Tarjetas Radio con "Incluida" / "+$10.00"
                          if (!grupo.multipleSelection)
                            Column(
                              children: grupo.options.map((opcion) {
                                final elegida = (_seleccionExtras[grupo.id] ?? [])
                                    .any((o) => o.id == opcion.id);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    onTap: () => _alternarOpcion(grupo, opcion),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                                      decoration: BoxDecoration(
                                        color: elegida ? const Color(0xFFF4F5FC) : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: elegida
                                              ? naviMorado.withValues(alpha: 0.45)
                                              : const Color(0xFFECEEF5),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            elegida
                                                ? Icons.radio_button_checked_rounded
                                                : Icons.radio_button_off_rounded,
                                            color: elegida ? naviMorado : Colors.black38,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              opcion.name,
                                              style: GoogleFonts.hankenGrotesk(
                                                fontSize: 14,
                                                fontWeight: elegida ? FontWeight.w700 : FontWeight.w500,
                                                color: naviOscuro,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            opcion.extraPrice <= 0
                                                ? 'Incluida'
                                                : '+\$${opcion.extraPrice.toStringAsFixed(2)}',
                                            style: GoogleFonts.hankenGrotesk(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: opcion.extraPrice <= 0 ? Colors.black54 : naviMorado,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )
                          // Estilo 2: Selección múltiple -> Pills blancos
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: grupo.options.map((opcion) {
                                final elegida = (_seleccionExtras[grupo.id] ?? [])
                                    .any((o) => o.id == opcion.id);
                                final etiquetaPrecio = opcion.extraPrice > 0
                                    ? '  +\$${opcion.extraPrice.toStringAsFixed(0)}'
                                    : '';

                                return InkWell(
                                  onTap: () => _alternarOpcion(grupo, opcion),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: elegida ? naviMorado : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: elegida ? naviMorado : const Color(0xFFE6E8F2),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: Text(
                                      '${opcion.name}$etiquetaPrecio',
                                      style: GoogleFonts.hankenGrotesk(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: elegida ? Colors.white : naviOscuro,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                        ],

                      const SizedBox(height: 22),

                      // Instrucciones especiales opcionales
                      Text(
                        'Notas especiales',
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: naviOscuro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _notasController,
                        maxLines: 2,
                        style: GoogleFonts.hankenGrotesk(fontSize: 13.5, color: naviOscuro),
                        decoration: InputDecoration(
                          hintText: 'Ej. Poco hielo, bien caliente, sin canela...',
                          hintStyle: GoogleFonts.hankenGrotesk(fontSize: 13, color: Colors.black38),
                          filled: true,
                          fillColor: Colors.white,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: Color(0xFFECEEF5), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: naviMorado, width: 1.4),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Tarjeta de Cantidad
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4FA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cantidad',
                                    style: GoogleFonts.bricolageGrotesque(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: naviOscuro,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Preparado al instante',
                                    style: GoogleFonts.hankenGrotesk(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _BotonStepper(
                                  icono: Icons.remove,
                                  esPrimario: false,
                                  onTap: () => _cambiarCantidad(-1),
                                ),
                                SizedBox(
                                  width: 34,
                                  child: Text(
                                    '$_cantidad',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.bricolageGrotesque(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: naviOscuro,
                                    ),
                                  ),
                                ),
                                _BotonStepper(
                                  icono: Icons.add,
                                  esPrimario: true,
                                  onTap: () => _cambiarCantidad(1),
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

              // Botón inferior ancho con total integrado a la derecha
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () {
                        final notaLimpia = _notasController.text.trim();
                        CarritoService().agregar(
                          producto,
                          cantidad: _cantidad,
                          tamanio: _tamanioSeleccionado,
                          notas: notaLimpia.isEmpty ? null : notaLimpia,
                          extras: _todasLasOpcionesElegidas,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${producto.nombre} agregado al carrito')),
                        );
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: naviMorado,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_bag_outlined, size: 20, color: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Agregar al carrito',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _BotonCircularFlotante extends StatelessWidget {
  const _BotonCircularFlotante({
    required this.icono,
    required this.onTap,
    this.colorIcono = const Color(0xFF2B2F5E),
  });

  final IconData icono;
  final VoidCallback onTap;
  final Color colorIcono;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: const Color(0x1F2B2F5E),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icono, size: 18, color: colorIcono),
        ),
      ),
    );
  }
}

class _BadgeRequerido extends StatelessWidget {
  const _BadgeRequerido({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: GoogleFonts.hankenGrotesk(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF5960A1),
        ),
      ),
    );
  }
}

class _BotonStepper extends StatelessWidget {
  const _BotonStepper({
    required this.icono,
    required this.esPrimario,
    required this.onTap,
  });

  final IconData icono;
  final bool esPrimario;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: esPrimario ? const Color(0xFF5960A1) : const Color(0xFFE4E6F4),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icono,
            size: 17,
            color: esPrimario ? Colors.white : const Color(0xFF5960A1),
          ),
        ),
      ),
    );
  }
}