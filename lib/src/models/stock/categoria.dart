import '../common/common.dart';

/// Categoría de productos (jerárquica).
///
/// Tabla: `stock.categorias`
class Categoria with Activatable implements EntityBase {

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      categoriaPadreId: json['categoria_padre_id'] as int?,
      orden: json['orden'] as int? ?? 0,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.categoriaPadreId,
    required this.orden,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  /// ID de la categoría padre (para jerarquía).
  final int? categoriaPadreId;

  /// Orden de visualización.
  final int orden;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria_padre_id': categoriaPadreId,
      'orden': orden,
      'activo': activo,
    };
  }
}
