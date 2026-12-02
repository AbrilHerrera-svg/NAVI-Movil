import 'package:navi/models/producto.dart';
import 'package:navi/services/servicio_api.dart';

class ServicioMenu {
  final ServicioApi _api = ServicioApi();

  Future<List<Producto>> obtenerMenu() async {
    final respuesta = await _api.get('/api/menu');
    final lista = respuesta as List;

    return lista
        .where(
          (item) => item['available'] == true && item['status'] == 'Activo',
        )
        .map((item) => Producto.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}