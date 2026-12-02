import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:navi/models/categoria.dart';
import 'package:navi/models/producto.dart';
import 'package:navi/screens/carrito/carrito_screen.dart';
import 'package:navi/screens/home/detalle_producto_screen.dart';
import 'package:navi/screens/perfil/perfil_screen.dart';
import 'package:navi/services/carrito_service.dart';
import 'package:navi/services/servicio_menu.dart';
import 'package:navi/services/servicio_negocio.dart';
import 'package:navi/widgets/barra_superior_navi.dart';
import 'package:navi/widgets/categoria_item.dart';
import 'package:navi/widgets/estado_vacio_navi.dart';
import 'package:navi/widgets/tarjeta_producto_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color naviMorado = Color(0xFF5960A1);
  static const Color naviCafe = Color(0xFFAC8572);
  static const Color naviOscuro = Color(0xFF2B2F5E);
  static const Color cafeSuave = Color(0xFFF3E8E1);
  static const Color fondoSuave = Color(0xFFEEF0FB);

  final ServicioMenu _servicioMenu = ServicioMenu();
  final ServicioNegocio _servicioNegocio = ServicioNegocio();
  final _busquedaController = TextEditingController();

  String _categoriaSeleccionada = 'Todos';
  bool _cargando = true;
  String? _error;
  List<Producto> _productos = [];
  String _nombreSucursal = '';

  @override
  void initState() {
    super.initState();
    _busquedaController.addListener(() => setState(() {}));
    _cargarMenu();
    _cargarNegocio();
  }

  Future<void> _cargarNegocio() async {
    try {
      final negocio = await _servicioNegocio.obtenerNegocio();
      if (!mounted) return;
      setState(() => _nombreSucursal = negocio.nombre);
    } catch (_) {
      // La ubicación es informativa; si falla, simplemente no se muestra.
    }
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _cargarMenu() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final productos = await _servicioMenu.obtenerMenu();
      if (!mounted) return;
      setState(() {
        _productos = productos;
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  List<Categoria> get _categorias {
    final nombres = _productos.map((p) => p.categoria).toSet().toList()..sort();
    return [
      const Categoria('Todos', Icons.coffee),
      ...nombres.map((nombre) => Categoria(nombre, Icons.local_cafe_outlined)),
    ];
  }

  String get _saludo {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Buenos días';
    if (hora < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  String get _nombreUsuario {
    final nombre = FirebaseAuth.instance.currentUser?.displayName;
    if (nombre == null || nombre.trim().isEmpty) return 'invitado';
    return nombre.trim().split(' ').first;
  }

  String _capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final query = _busquedaController.text.trim().toLowerCase();
    final productosFiltrados = _productos.where((p) {
      final coincideCategoria =
          _categoriaSeleccionada == 'Todos' || p.categoria == _categoriaSeleccionada;
      final coincideBusqueda = query.isEmpty ||
          p.nombre.toLowerCase().contains(query) ||
          p.descripcion.toLowerCase().contains(query);
      return coincideCategoria && coincideBusqueda;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FF),
      appBar: BarraSuperiorNavi(
        seccion: 'Menú',
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PerfilScreen())),
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: naviMorado,
              child: Icon(Icons.person, color: Colors.white, size: 18),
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
              Expanded(child: _construirContenido(productosFiltrados, query)),
              ListenableBuilder(
                listenable: CarritoService(),
                builder: (context, _) {
                  final carrito = CarritoService();
                  if (carrito.totalItems == 0) return const SizedBox.shrink();

                  return Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: fondoSuave,
                      boxShadow: const [BoxShadow(color: Color(0x1A5960A1), blurRadius: 12, offset: Offset(0, -2))],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(color: naviMorado, borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.shopping_bag, color: Colors.white, size: 17),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${carrito.totalItems} productos en orden',
                                    style: GoogleFonts.hankenGrotesk(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),
                                Text('\$${carrito.totalPrecio.toStringAsFixed(2)}',
                                    style: GoogleFonts.bricolageGrotesque(
                                        fontWeight: FontWeight.w800, color: naviOscuro, fontSize: 21, height: 1.1)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CarritoScreen())),
                            style: FilledButton.styleFrom(
                              backgroundColor: naviMorado,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Ver carrito', style: GoogleFonts.bricolageGrotesque(fontWeight: FontWeight.w700, fontSize: 14)),
                                const SizedBox(width: 5),
                                const Icon(Icons.arrow_forward, size: 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirContenido(List<Producto> productosFiltrados, String query) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator(color: naviMorado));
    }

    if (_error != null) {
      return EstadoVacioNavi(
        icono: Icons.wifi_off,
        titulo: _error!.contains('No autorizado') || _error!.contains('Token')
            ? 'Inicia sesión para ver el menú'
            : 'No se pudo cargar el menú',
        subtitulo: _error,
        accion: OutlinedButton(onPressed: _cargarMenu, child: const Text('Reintentar')),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarMenu,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _saludo.toUpperCase(),
                          style: GoogleFonts.hankenGrotesk(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.4,
                            color: naviCafe,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _capitalizar(_nombreUsuario),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                            height: 1.05,
                            color: naviOscuro,
                          ),
                        ),
                        if (_nombreSucursal.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: naviMorado),
                              const SizedBox(width: 4),
                              Text(
                                _nombreSucursal,
                                style: GoogleFonts.hankenGrotesk(fontSize: 14, fontWeight: FontWeight.w600, color: naviMorado),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  ListenableBuilder(
                    listenable: CarritoService(),
                    builder: (context, _) {
                      final total = CarritoService().totalItems;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(color: fondoSuave, borderRadius: BorderRadius.circular(12)),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.shopping_bag_outlined, color: naviMorado, size: 20),
                              onPressed: () =>
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CarritoScreen())),
                            ),
                          ),
                          if (total > 0)
                            Positioned(
                              top: -4,
                              right: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: naviMorado, shape: BoxShape.circle),
                                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                                child: Text('$total',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFECEEF5),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x142B2F5E),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _busquedaController,
                  style: GoogleFonts.hankenGrotesk(fontSize: 14.5, fontWeight: FontWeight.w500, color: naviOscuro),
                  decoration: InputDecoration(
                    hintText: 'Buscar cafés, matcha, panadería...',
                    hintStyle: GoogleFonts.hankenGrotesk(fontSize: 14, color: const Color(0xFF6E738B)),
                    prefixIcon: const Icon(Icons.search, color: naviMorado, size: 21),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, color: naviMorado, size: 19),
                            onPressed: () => _busquedaController.clear(),
                          )
                        : const Icon(Icons.tune, color: naviMorado, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFECEEF5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 54,
              child: Theme(
                data: Theme.of(context).copyWith(
                  chipTheme: ChipTheme.of(context).copyWith(
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  itemCount: _categorias.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final cat = _categorias[index];
                    return CategoriaItem(
                      categoria: cat,
                      isSelected: cat.nombre == _categoriaSeleccionada,
                      onTap: () => setState(() => _categoriaSeleccionada = cat.nombre),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(color: cafeSuave, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    const Icon(Icons.bolt, size: 17, color: naviCafe),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: GoogleFonts.hankenGrotesk(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                          children: [
                            const TextSpan(text: 'Tiempo estimado de retiro: '),
                            TextSpan(
                              text: '6-9 min',
                              style: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w800, color: naviMorado),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _categoriaSeleccionada == 'Todos' ? 'Nuestro menú' : _categoriaSeleccionada,
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: naviOscuro,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Elige tu favorito y pídelo sin filas',
                    style: GoogleFonts.hankenGrotesk(fontSize: 14, color: Colors.black45, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          if (productosFiltrados.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    query.isNotEmpty
                        ? 'No encontramos productos para "$query"'
                        : 'Todavía no hay productos en esta categoría',
                    style: GoogleFonts.hankenGrotesk(color: Colors.black45),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              sliver: SliverList.separated(
                itemCount: productosFiltrados.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final prod = productosFiltrados[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleProductoScreen(producto: prod))),
                    child: TarjetaProductoMenu(
                      producto: prod,
                      variante: index,
                      onAgregar: () {
                        if (prod.tieneVariosTamanios) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => DetalleProductoScreen(producto: prod)));
                          return;
                        }
                        CarritoService().agregar(prod);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${prod.nombre} agregado al carrito')),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}