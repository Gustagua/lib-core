import 'dart:convert';

import '../common/common.dart';

/// Producto del catálogo de stock.
///
/// Tabla: `stock.items`
/// Usado por piletería para registrar productos utilizados en reportes.
class Item with Activatable implements EntityBase {

  factory Item.fromJson(Map<String, dynamic> json) {
    // metadata puede venir como Map (JSONB parsed) o String (TEXT/JSON serializado)
    Map<String, dynamic> metadata = {};
    final rawMetadata = json['metadata'];
    if (rawMetadata is Map<String, dynamic>) {
      metadata = rawMetadata;
    } else if (rawMetadata is String && rawMetadata.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMetadata);
        if (decoded is Map<String, dynamic>) {
          metadata = decoded;
        }
      } catch (_) {
        // Ignorar errores de parsing, usar metadata vacío
      }
    }

    return Item(
      id: json['id'] as int,
      categoriaId: json['categoria_id'] as int,
      marcaId: json['marca_id'] as int?,
      unidadMedidaId: json['unidad_medida_id'] as int?,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      codigo: json['codigo'] as String?,
      concentracion: (json['concentracion'] as num?)?.toDouble(),
      tipo: json['tipo'] as String? ?? 'producto',
      activo: json['activo'] as bool? ?? true,
      metadata: metadata,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  Item({
    required this.id,
    required this.categoriaId,
    this.marcaId,
    this.unidadMedidaId,
    required this.nombre,
    this.descripcion,
    this.codigo,
    this.concentracion,
    required this.tipo,
    required this.activo,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  /// FK a categoría.
  final int categoriaId;

  /// FK a marca (opcional).
  final int? marcaId;

  /// FK a unidad de medida (opcional).
  final int? unidadMedidaId;

  final String nombre;
  final String? descripcion;

  /// SKU o código interno.
  final String? codigo;

  /// Concentración para químicos (ej: cloro al 15%).
  final double? concentracion;

  /// Tipo: 'producto', 'material', 'equipamiento'.
  final String tipo;

  @override
  final bool activo;

  final Map<String, dynamic> metadata;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'categoria_id': categoriaId,
      'marca_id': marcaId,
      'unidad_medida_id': unidadMedidaId,
      'nombre': nombre,
      'descripcion': descripcion,
      'codigo': codigo,
      'concentracion': concentracion,
      'tipo': tipo,
      'activo': activo,
      'metadata': metadata,
    };
  }
}
