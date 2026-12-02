import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:navi/models/modificador_producto.dart';

class ServicioModificadores {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<ModificadorProducto>> obtenerPorCategoria(String categoria) async {
    try {
      debugPrint('🔍 Buscando extras para categoría: "$categoria"');

      // Traemos todos los documentos de productModifiers para diagnosticar y filtrar localmente
      final snapshot = await _db.collection('productModifiers').get();
      debugPrint('📦 Total docs encontrados en productModifiers: ${snapshot.docs.length}');

      final catNormalizada = _normalizar(categoria);
      final resultado = <ModificadorProducto>[];

      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          debugPrint('   📄 Doc [${doc.id}] -> active: ${data['active']}, appliesToCategories:${data['appliesToCategories']}');

          final mod = ModificadorProducto.fromFirestore(doc.id, data);
          if (!mod.active) continue;

          final coincide = mod.appliesToCategories.any(
            (c) => _normalizar(c) == catNormalizada,
          );

          if (coincide) {
            resultado.add(mod);
          }
        } catch (e) {
          debugPrint('⚠️ Doc [${doc.id}] omitido por error al leerlo: $e');
        }
      }

      debugPrint('✅ Grupos que coincidieron para "$categoria": ${resultado.length}');
      return resultado;
    } catch (e, stack) {
      debugPrint('❌ ERROR leyendo productModifiers en Firestore: $e');
      debugPrint('$stack');
      rethrow;
    }
  }

  /// Convierte a minúsculas, quita espacios extra y elimina acentos para evitar fallos por ortografía
  String _normalizar(String texto) {
    return texto
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }
}