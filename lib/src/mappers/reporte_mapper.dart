// lib/src/mappers/reporte_mapper.dart
//
// Mapper para convertir JSON de Supabase a entidades Reporte.
// Extrae la lógica de parsing compleja del factory Reporte.fromJson.

import '../models/common/common.dart';
import '../models/pileteria/pileteria.dart';

/// Mapper para conversión de JSON a Reporte y sus entidades relacionadas.
///
/// Maneja:
/// - Parsing de datos relacionados (mediciones, imágenes, items, tareas)
/// - Filtrado de nulls de LEFT JOINs
/// - Extracción de datos de JOINs anidados (piscina, cuenta, piletero)
class ReporteMapper {
  const ReporteMapper._();

  /// Convierte un JSON de Supabase a un Reporte.
  ///
  /// Espera el formato de respuesta de un query con JOINs:
  /// ```sql
  /// SELECT *, 
  ///   piscinas:piscina_id(nombre, cuentas:cuenta_id(nombre)),
  ///   profiles:piletero_id(nombre, apellido),
  ///   reporte_mediciones(...),
  ///   reporte_imagenes(...),
  ///   reporte_items(...),
  ///   reporte_tareas(...)
  /// FROM pileteria.reportes
  /// ```
  static Reporte fromJson(Map<String, dynamic> json) {
    return Reporte(
      id: json['id'] as int,
      piscinaId: json['piscina_id'] as int,
      pileteroId: json['piletero_id'] as String,
      estado: EstadoReporte.fromString(json['estado'] as String? ?? 'enviado'),
      observaciones: json['observaciones'] as String?,
      realizadoEn: DateTime.parse(json['realizado_en'] as String),
      revisadoEn: json['revisado_en'] != null
          ? DateTime.parse(json['revisado_en'] as String)
          : null,
      revisorId: json['revisor_id'] as String?,
      clientLocalId: json['client_local_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(
          json['updated_at'] as String? ?? json['created_at'] as String),
      // Datos relacionados
      mediciones: parseMediciones(json['reporte_mediciones']),
      imagenes: parseImagenes(json['reporte_imagenes']),
      items: parseItems(json['reporte_items']),
      tareas: parseTareas(json['reporte_tareas']),
      piscinaNombre: extractPiscinaNombre(json['piscinas']),
      cuentaNombre: extractCuentaNombre(json['piscinas']),
      pileteroNombre: extractPileteroNombre(json['profiles']),
    );
  }

  /// Parsea lista de mediciones, filtrando nulls de LEFT JOIN.
  static List<ReporteMedicion>? parseMediciones(dynamic raw) {
    if (raw == null) return null;
    final list = raw as List;
    return list
        .where((e) => e != null && e['medicion_tipo_id'] != null)
        .map((e) => ReporteMedicion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Parsea lista de imágenes, filtrando nulls de LEFT JOIN.
  static List<ReporteImagen>? parseImagenes(dynamic raw) {
    if (raw == null) return null;
    final list = raw as List;
    return list
        .where((e) => e != null && e['id'] != null)
        .map((e) => ReporteImagen.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Parsea lista de items/productos, filtrando nulls de LEFT JOIN.
  static List<ReporteItem>? parseItems(dynamic raw) {
    if (raw == null) return null;
    final list = raw as List;
    return list
        .where((e) => e != null && e['item_id'] != null)
        .map((e) => ReporteItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Parsea lista de tareas, filtrando nulls de LEFT JOIN.
  static List<ReporteTarea>? parseTareas(dynamic raw) {
    if (raw == null) return null;
    final list = raw as List;
    return list
        .where((e) => e != null && e['tarea_id'] != null)
        .map((e) => ReporteTarea.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Extrae nombre de piscina del JOIN anidado.
  static String? extractPiscinaNombre(dynamic raw) {
    if (raw == null) return null;
    final piscina = raw as Map<String, dynamic>;
    return piscina['nombre'] as String?;
  }

  /// Extrae nombre de cuenta del JOIN anidado (piscina -> cuenta).
  static String? extractCuentaNombre(dynamic raw) {
    if (raw == null) return null;
    final piscina = raw as Map<String, dynamic>;
    if (piscina['cuentas'] == null) return null;
    return (piscina['cuentas'] as Map<String, dynamic>)['nombre'] as String?;
  }

  /// Extrae nombre completo del piletero del JOIN.
  static String? extractPileteroNombre(dynamic raw) {
    if (raw == null) return null;
    final profile = raw as Map<String, dynamic>;
    final nombre = profile['nombre'] as String? ?? '';
    final apellido = profile['apellido'] as String? ?? '';
    final fullName = '$nombre $apellido'.trim();
    return fullName.isEmpty ? null : fullName;
  }
}
