import '../common/common.dart';

/// Marca de productos.
///
/// Tabla: `stock.marcas`
class Marca with Activatable implements EntityBase {

  factory Marca.fromJson(Map<String, dynamic> json) {
    return Marca(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      logoUrl: json['logo_url'] as String?,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  Marca({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.logoUrl,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  /// URL del logo de la marca.
  final String? logoUrl;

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
      'logo_url': logoUrl,
      'activo': activo,
    };
  }
}
