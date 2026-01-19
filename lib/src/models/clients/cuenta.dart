import '../common/common.dart';

/// Cuenta de cliente en Gustagua.
///
/// Tabla: `clients.cuentas`
/// Puede ser individual (persona), empresa (hotel) o interno (Gustagua).
class Cuenta with Activatable implements EntityBase {
  Cuenta({
    required this.id,
    required this.tipo,
    required this.nombre,
    this.razonSocial,
    this.cuit,
    this.direccion,
    this.telefono,
    this.email,
    this.serviciosContratados = const [],
    this.metadata = const {},
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  /// UUID de la cuenta.
  final String id;

  /// Tipo de cuenta (individual, empresa, interno).
  final TipoCuenta tipo;

  /// Nombre comercial o de fantasía.
  final String nombre;

  /// Razón social (para empresas).
  final String? razonSocial;

  /// CUIT/CUIL.
  final String? cuit;

  final String? direccion;
  final String? telefono;
  final String? email;

  /// Lista de códigos de servicios contratados.
  final List<String> serviciosContratados;

  final Map<String, dynamic> metadata;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  factory Cuenta.fromJson(Map<String, dynamic> json) {
    return Cuenta(
      id: json['id'] as String,
      tipo: TipoCuenta.fromString(json['tipo'] as String? ?? 'individual'),
      nombre: json['nombre'] as String,
      razonSocial: json['razon_social'] as String?,
      cuit: json['cuit'] as String?,
      direccion: json['direccion'] as String?,
      telefono: json['telefono'] as String?,
      email: json['email'] as String?,
      serviciosContratados: (json['servicios_contratados'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo': tipo.value,
      'nombre': nombre,
      'razon_social': razonSocial,
      'cuit': cuit,
      'direccion': direccion,
      'telefono': telefono,
      'email': email,
      'servicios_contratados': serviciosContratados,
      'metadata': metadata,
      'activo': activo,
    };
  }
}
