/// En Flutter Web, un campo de Firestore guardado como "Integer" (en vez de
/// "Decimal") puede llegar envuelto en un tipo Int64 que dart2js no sabe
/// convertir directamente. Pasar por toString() evita ese crash.
double _parseDouble(dynamic value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

class OpcionExtra {
  final String id;
  final String name;
  final double extraPrice;
  final bool available;
  final String groupId;

  const OpcionExtra({
    required this.id,
    required this.name,
    required this.extraPrice,
    this.available = true,
    this.groupId = '',
  });

  factory OpcionExtra.fromMap(Map<String, dynamic> map, {String groupId = ''}) {
    return OpcionExtra(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      extraPrice: _parseDouble(map['price']),
      available: map['available'] as bool? ?? true,
      groupId: groupId,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': extraPrice,
      };
}

class ModificadorProducto {
  final String id;
  final String name;
  final List<String> appliesToCategories;
  final bool multipleSelection;
  final bool requiredField;
  final bool active;
  final List<OpcionExtra> options;

  const ModificadorProducto({
    required this.id,
    required this.name,
    required this.appliesToCategories,
    this.multipleSelection = false,
    this.requiredField = false,
    this.active = true,
    this.options = const [],
  });

  factory ModificadorProducto.fromFirestore(String docId, Map<String, dynamic> json) {
    final categoriasRaw = json['appliesToCategories'] as List? ?? [];
    final opcionesRaw = json['options'] as List? ?? [];

    return ModificadorProducto(
      id: docId,
      name: json['name'] as String? ?? '',
      appliesToCategories: categoriasRaw.map((e) => e.toString().trim()).toList(),
      multipleSelection: json['multipleSelection'] as bool? ?? false,
      requiredField: json['required'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      options: opcionesRaw
          .map((e) => OpcionExtra.fromMap(Map<String, dynamic>.from(e as Map), groupId: docId))
          .where((o) => o.available)
          .toList(),
    );
  }
}