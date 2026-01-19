import '../common/common.dart';

/// Unidad de medida para productos.
///
/// Tabla: `stock.unidades_medida`
class UnidadMedida with Activatable implements EntityBase {
  UnidadMedida({
    required this.id,
    required this.nombre,
    required this.abreviatura,
    this.tipo,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  /// Nombre completo (ej: 'Kilogramo').
  final String nombre;

  /// Abreviatura (ej: 'kg').
  final String abreviatura;

  /// Tipo de unidad: 'peso', 'volumen', 'unidad', 'longitud'.
  final String? tipo;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  factory UnidadMedida.fromJson(Map<String, dynamic> json) {
    return UnidadMedida(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      abreviatura: json['abreviatura'] as String,
      tipo: json['tipo'] as String?,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'abreviatura': abreviatura,
      'tipo': tipo,
      'activo': activo,
    };
  }
}
