import '../common/common.dart';

/// Reporte de visita de piletero a piscina.
///
/// Tabla: `pileteria.reportes`
class Reporte implements EntityBase {
  Reporte({
    required this.id,
    required this.piscinaId,
    required this.pileteroId,
    required this.estado,
    this.reactivoPh,
    this.reactivoCloro,
    this.salPpm,
    this.temperatura,
    this.porcentajeProduccion,
    this.observaciones,
    required this.realizadoEn,
    this.revisadoEn,
    this.revisorId,
    this.clientLocalId,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
    // Datos relacionados (opcionales, se llenan según el query)
    this.imagenes,
    this.items,
    this.tareas,
    // Datos de piscina/cuenta (poblados via JOIN)
    this.piscinaNombre,
    this.cuentaNombre,
    this.pileteroNombre,
  });

  final int id;

  /// FK a piscina.
  final int piscinaId;

  /// UUID del piletero que realizó el reporte.
  final String pileteroId;

  /// Estado del ciclo de vida.
  final EstadoReporte estado;

  /// Medición de pH (0.00 - 14.00).
  final double? reactivoPh;

  /// Medición de cloro en ppm.
  final double? reactivoCloro;

  /// Sal en ppm (para piscinas salinas).
  final int? salPpm;

  /// Temperatura del agua en °C.
  final double? temperatura;

  /// Porcentaje de producción (0-100).
  final int? porcentajeProduccion;

  /// Observaciones del piletero.
  final String? observaciones;

  /// Fecha/hora de realización de la visita.
  final DateTime realizadoEn;

  /// Fecha/hora de revisión (si aplica).
  final DateTime? revisadoEn;

  /// UUID del revisor (si fue revisado).
  final String? revisorId;

  /// UUID local del draft para idempotencia.
  final String? clientLocalId;

  final Map<String, dynamic> metadata;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  // ══════════════════════════════════════════════════════════════════════════
  // DATOS RELACIONADOS (opcionales, se llenan con JOINs)
  // ══════════════════════════════════════════════════════════════════════════

  /// Imágenes del reporte (de reporte_imagenes).
  final List<ReporteImagen>? imagenes;

  /// Productos usados (de reporte_items).
  final List<ReporteItem>? items;

  /// Tareas realizadas (de reporte_tareas).
  final List<ReporteTarea>? tareas;

  /// Nombre de la piscina (de JOIN con piscinas).
  final String? piscinaNombre;

  /// Nombre de la cuenta/hotel (de JOIN con piscinas -> cuentas).
  final String? cuentaNombre;

  /// Nombre del piletero (de JOIN con profiles).
  final String? pileteroNombre;

  /// Helper: ¿Tiene imágenes cargadas?
  bool get tieneImagenes => imagenes != null && imagenes!.isNotEmpty;

  /// Helper: ¿Tiene productos cargados?
  bool get tieneItems => items != null && items!.isNotEmpty;

  /// Helper: ¿Tiene tareas cargadas?
  bool get tieneTareas => tareas != null && tareas!.isNotEmpty;

  factory Reporte.fromJson(Map<String, dynamic> json) {
    // Parsear datos relacionados si están presentes (del JOIN)
    List<ReporteImagen>? imagenes;
    if (json['reporte_imagenes'] != null) {
      imagenes = (json['reporte_imagenes'] as List)
          .map((e) => ReporteImagen.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<ReporteItem>? items;
    if (json['reporte_items'] != null) {
      final itemsList = json['reporte_items'] as List;
      // Filtrar nulls que vienen del LEFT JOIN cuando no hay items
      items = itemsList
          .where((e) => e != null && e['item_id'] != null)
          .map((e) => ReporteItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    List<ReporteTarea>? tareas;
    if (json['reporte_tareas'] != null) {
      final tareasList = json['reporte_tareas'] as List;
      tareas = tareasList
          .where((e) => e != null && e['tarea_id'] != null)
          .map((e) => ReporteTarea.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Extraer nombre de piscina (del JOIN)
    String? piscinaNombre;
    String? cuentaNombre;
    if (json['piscinas'] != null) {
      final piscina = json['piscinas'] as Map<String, dynamic>;
      piscinaNombre = piscina['nombre'] as String?;
      // Cuenta puede estar anidada en piscina
      if (piscina['cuentas'] != null) {
        cuentaNombre = (piscina['cuentas'] as Map<String, dynamic>)['nombre'] as String?;
      }
    }

    // Extraer nombre del piletero (del JOIN)
    String? pileteroNombre;
    if (json['profiles'] != null) {
      final profile = json['profiles'] as Map<String, dynamic>;
      final nombre = profile['nombre'] as String? ?? '';
      final apellido = profile['apellido'] as String? ?? '';
      pileteroNombre = '$nombre $apellido'.trim();
      if (pileteroNombre.isEmpty) {
        pileteroNombre = null;
      }
    }

    return Reporte(
      id: json['id'] as int,
      piscinaId: json['piscina_id'] as int,
      pileteroId: json['piletero_id'] as String,
      estado: EstadoReporte.fromString(json['estado'] as String? ?? 'enviado'),
      reactivoPh: (json['reactivo_ph'] as num?)?.toDouble(),
      reactivoCloro: (json['reactivo_cloro'] as num?)?.toDouble(),
      salPpm: json['sal_ppm'] as int?,
      temperatura: (json['temperatura'] as num?)?.toDouble(),
      porcentajeProduccion: json['porcentaje_produccion'] as int?,
      observaciones: json['observaciones'] as String?,
      realizadoEn: DateTime.parse(json['realizado_en'] as String),
      revisadoEn: json['revisado_en'] != null
          ? DateTime.parse(json['revisado_en'] as String)
          : null,
      revisorId: json['revisor_id'] as String?,
      clientLocalId: json['client_local_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? json['created_at'] as String),
      // Datos relacionados
      imagenes: imagenes,
      items: items,
      tareas: tareas,
      piscinaNombre: piscinaNombre,
      cuentaNombre: cuentaNombre,
      pileteroNombre: pileteroNombre,
    );
  }

  /// Crea una copia con datos relacionados nuevos.
  Reporte copyWithRelated({
    List<ReporteImagen>? imagenes,
    List<ReporteItem>? items,
    List<ReporteTarea>? tareas,
    String? piscinaNombre,
    String? cuentaNombre,
    String? pileteroNombre,
  }) {
    return Reporte(
      id: id,
      piscinaId: piscinaId,
      pileteroId: pileteroId,
      estado: estado,
      reactivoPh: reactivoPh,
      reactivoCloro: reactivoCloro,
      salPpm: salPpm,
      temperatura: temperatura,
      porcentajeProduccion: porcentajeProduccion,
      observaciones: observaciones,
      realizadoEn: realizadoEn,
      revisadoEn: revisadoEn,
      revisorId: revisorId,
      clientLocalId: clientLocalId,
      metadata: metadata,
      createdAt: createdAt,
      updatedAt: updatedAt,
      imagenes: imagenes ?? this.imagenes,
      items: items ?? this.items,
      tareas: tareas ?? this.tareas,
      piscinaNombre: piscinaNombre ?? this.piscinaNombre,
      cuentaNombre: cuentaNombre ?? this.cuentaNombre,
      pileteroNombre: pileteroNombre ?? this.pileteroNombre,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'piscina_id': piscinaId,
      'piletero_id': pileteroId,
      'estado': estado.value,
      'reactivo_ph': reactivoPh,
      'reactivo_cloro': reactivoCloro,
      'sal_ppm': salPpm,
      'temperatura': temperatura,
      'porcentaje_produccion': porcentajeProduccion,
      'observaciones': observaciones,
      'realizado_en': realizadoEn.toIso8601String(),
      'revisado_en': revisadoEn?.toIso8601String(),
      'revisor_id': revisorId,
      'client_local_id': clientLocalId,
      'metadata': metadata,
    };
  }
}

/// Producto usado en un reporte.
///
/// Tabla: `pileteria.reporte_items`
class ReporteItem {
  ReporteItem({
    required this.reporteId,
    required this.itemId,
    this.cantidadUsada,
    this.nombreSnapshot,
    this.marcaSnapshot,
  });

  final int reporteId;
  final int itemId;

  /// Cantidad utilizada.
  final double? cantidadUsada;

  /// Snapshot del nombre del producto al momento.
  final String? nombreSnapshot;

  /// Snapshot de la marca al momento.
  final String? marcaSnapshot;

  factory ReporteItem.fromJson(Map<String, dynamic> json) {
    return ReporteItem(
      reporteId: json['reporte_id'] as int,
      itemId: json['item_id'] as int,
      cantidadUsada: (json['cantidad_usada'] as num?)?.toDouble(),
      nombreSnapshot: json['nombre_snapshot'] as String?,
      marcaSnapshot: json['marca_snapshot'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reporte_id': reporteId,
      'item_id': itemId,
      'cantidad_usada': cantidadUsada,
      'nombre_snapshot': nombreSnapshot,
      'marca_snapshot': marcaSnapshot,
    };
  }
}

/// Tarea completada en un reporte.
///
/// Tabla: `pileteria.reporte_tareas`
class ReporteTarea {
  ReporteTarea({
    required this.reporteId,
    required this.tareaId,
    this.observacion,
  });

  final int reporteId;
  final int tareaId;

  /// Observación específica de la tarea.
  final String? observacion;

  factory ReporteTarea.fromJson(Map<String, dynamic> json) {
    return ReporteTarea(
      reporteId: json['reporte_id'] as int,
      tareaId: json['tarea_id'] as int,
      observacion: json['observacion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reporte_id': reporteId,
      'tarea_id': tareaId,
      'observacion': observacion,
    };
  }
}

/// Imagen adjunta a un reporte.
///
/// Tabla: `pileteria.reporte_imagenes`
class ReporteImagen {
  ReporteImagen({
    required this.id,
    required this.reporteId,
    required this.url,
    required this.createdAt,
  });

  final int id;
  final int reporteId;

  /// URL de la imagen en Cloudflare R2.
  final String url;

  final DateTime createdAt;

  factory ReporteImagen.fromJson(Map<String, dynamic> json) {
    return ReporteImagen(
      id: json['id'] as int,
      reporteId: json['reporte_id'] as int,
      url: json['url'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reporte_id': reporteId,
      'url': url,
    };
  }
}
