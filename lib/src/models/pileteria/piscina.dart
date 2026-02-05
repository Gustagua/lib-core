import '../common/common.dart';

/// Piscina gestionada por Gustagua.
///
/// Tabla: `pileteria.piscinas`
class Piscina with Activatable implements EntityBase {
  // Constructor primero (CC-009)
  Piscina({
    required this.id,
    required this.cuentaId,
    required this.nombre,
    this.litros,
    this.superficieM2,
    this.descripcion,
    this.ubicacion,
    required this.activo,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory Piscina.fromJson(Map<String, dynamic> json) {
    return Piscina(
      id: json['id'] as int,
      cuentaId: json['cuenta_id'] as String,
      nombre: json['nombre'] as String,
      litros: json['litros'] as int?,
      superficieM2: json['superficie_m2'] as int?,
      descripcion: json['descripcion'] as String?,
      ubicacion: json['ubicacion'] as String?,
      activo: json['activo'] as bool? ?? true,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final int id;

  /// UUID de la cuenta propietaria.
  final String cuentaId;

  final String nombre;

  /// Volumen en litros.
  final int? litros;

  /// Superficie en metros cuadrados.
  final int? superficieM2;

  final String? descripcion;

  /// Ubicación dentro del predio.
  final String? ubicacion;

  @override
  final bool activo;

  final Map<String, dynamic> metadata;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'cuenta_id': cuentaId,
      'nombre': nombre,
      'litros': litros,
      'superficie_m2': superficieM2,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'activo': activo,
      'metadata': metadata,
    };
  }
}
