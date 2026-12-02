import 'package:navi/models/producto.dart';
import 'package:navi/services/servicio_api.dart';

/// Trae el menú real desde el backend de NAVI-web (colección "menuItems" de
/// Firestore, vía GET /api/menu) y lo convierte al modelo Producto que usa
/// la UI. Requiere que el usuario tenga una sesión de Firebase Auth válida
/// (el endpoint exige token); con "Continuar como invitado" no hay token y
/// la llamada responderá 401.
class ServicioMenu {
  final ServicioApi _api = ServicioApi();

  Future<List<Producto>> obtenerMenu() async {
    final respuesta = await _api.get('/api/menu');
    final lista = (respuesta as List).cast<Map<String, dynamic>>();

    return lista
        .where(
          (item) => item['available'] == true && item['status'] == 'Activo',
        )
        .map(Producto.fromJson)
        .toList();
  }
}
