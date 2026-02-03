import '../common/common.dart';

/// Reporte de visita de piletero a piscina.
///
/// Tabla: `pileteria.reportes`
///
/// Las mediciones se almacenan en [mediciones] (tabla `reporte_mediciones`),
/// no como campos directos del reporte.
class Reporte implements EntityBase {

  factory Reporte.fromJson(Map<String, dynamic> json) {
    // Parsear mediciones si están presentes
    List<ReporteMedicion>? mediciones;
    if (json['reporte_mediciones'] != null) {
      final medicionesList = json['reporte_mediciones'] as List;
      mediciones = medicionesList
          .where((e) => e != null && e['medicion_tipo_id'] != null)
          .map((e) => ReporteMedicion.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Parsear datos relacionados si están presentes (del JOIN)
    List<ReporteImagen>? imagenes;
    if (json['reporte_imagenes'] != null) {
      final imagenesList = json['reporte_imagenes'] as List;
      // Filtrar nulls que vienen del LEFT JOIN cuando no hay imágenes
      imagenes = imagenesList
          .where((e) => e != null && e['id'] != null)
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
      mediciones: mediciones,
      imagenes: imagenes,
      items: items,
      tareas: tareas,
      piscinaNombre: piscinaNombre,
      cuentaNombre: cuentaNombre,
      pileteroNombre: pileteroNombre,
    );
  }
  Reporte({
    required this.id,
    required this.piscinaId,
    required this.pileteroId,
    required this.estado,
    this.observaciones,
    required this.realizadoEn,
    this.revisadoEn,
    this.revisorId,
    this.clientLocalId,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
    // Datos relacionados (opcionales, se llenan según el query)
    this.mediciones,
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

  /// Estado de la piscina (muy_malo, malo, regular, bueno, excelente).
  final EstadoReporte estado;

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

  /// Mediciones del reporte (de reporte_mediciones).
  /// Sistema flexible: cada medición tiene tipo (pH, cloro, etc) y valor.
  final List<ReporteMedicion>? mediciones;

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

  /// Helper: ¿Tiene mediciones cargadas?
  bool get tieneMediciones => mediciones != null && mediciones!.isNotEmpty;

  /// Obtiene el valor de una medición por código de tipo.
  /// Retorna null si no existe o no está cargada.
  double? getMedicionValor(String tipoCodigo) {
    if (mediciones == null) return null;
    final m = mediciones!.where((m) => m.tipoCodigo == tipoCodigo).firstOrNull;
    return m?.valorDecimal ?? m?.valorEntero?.toDouble();
  }

  /// Obtiene pH (shorthand para getMedicionValor('ph'))
  double? get ph => getMedicionValor('ph');

  /// Obtiene cloro libre (shorthand)
  double? get cloroLibre => getMedicionValor('cloro_libre');

  /// Obtiene sal en ppm (shorthand)
  double? get salPpm => getMedicionValor('sal_ppm');

  /// Obtiene temperatura (shorthand)
  double? get temperatura => getMedicionValor('temperatura');

  /// Obtiene producción de cloro % (shorthand)
  int? get produccionCloro => getMedicionValor('produccion_cloro')?.toInt();

  /// Crea una copia con datos relacionados nuevos.
  Reporte copyWithRelated({
    List<ReporteMedicion>? mediciones,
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
      observaciones: observaciones,
      realizadoEn: realizadoEn,
      revisadoEn: revisadoEn,
      revisorId: revisorId,
      clientLocalId: clientLocalId,
      metadata: metadata,
      createdAt: createdAt,
      updatedAt: updatedAt,
      mediciones: mediciones ?? this.mediciones,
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
      'observaciones': observaciones,
      'realizado_en': realizadoEn.toIso8601String(),
      'revisado_en': revisadoEn?.toIso8601String(),
      'revisor_id': revisorId,
      'client_local_id': clientLocalId,
      'metadata': metadata,
    };
  }
}

/// Medición registrada en un reporte.
///
/// Tabla: `pileteria.reporte_mediciones`
/// Sistema flexible que permite cualquier tipo de medición configurada.
class ReporteMedicion {

  factory ReporteMedicion.fromJson(Map<String, dynamic> json) {
    // Extraer datos del tipo si viene del JOIN
    String? tipoCodigo;
    String? tipoNombre;
    String? tipoUnidad;
    if (json['medicion_tipos'] != null) {
      final tipo = json['medicion_tipos'] as Map<String, dynamic>;
      tipoCodigo = tipo['codigo'] as String?;
      tipoNombre = tipo['nombre'] as String?;
      tipoUnidad = tipo['unidad'] as String?;
    }

    return ReporteMedicion(
      id: json['id'] as int?,
      reporteId: json['reporte_id'] as int?,
      medicionTipoId: json['medicion_tipo_id'] as int,
      valorDecimal: (json['valor_decimal'] as num?)?.toDouble(),
      valorEntero: json['valor_entero'] as int?,
      valorEnum: json['valor_enum'] as String?,
      estado: json['estado'] as String?,
      tipoCodigo: tipoCodigo,
      tipoNombre: tipoNombre,
      tipoUnidad: tipoUnidad,
    );
  }
  ReporteMedicion({
    this.id,
    this.reporteId,
    required this.medicionTipoId,
    this.valorDecimal,
    this.valorEntero,
    this.valorEnum,
    this.estado,
    this.tipoCodigo,
    this.tipoNombre,
    this.tipoUnidad,
  });

  final int? id;
  final int? reporteId;

  /// FK a medicion_tipos (1=pH, 2=cloro, 3=sal, etc).
  final int medicionTipoId;

  /// Valor para mediciones decimales (pH, cloro, temperatura).
  final double? valorDecimal;

  /// Valor para mediciones enteras (producción %).
  final int? valorEntero;

  /// Valor para mediciones enum (estado_piscina).
  final String? valorEnum;

  /// Estado calculado (critico_bajo, warning_bajo, ideal, etc).
  final String? estado;

  // Datos del tipo de medición (del JOIN con medicion_tipos)
  final String? tipoCodigo;
  final String? tipoNombre;
  final String? tipoUnidad;

  /// Valor numérico unificado (decimal o entero).
  double? get valorNumerico => valorDecimal ?? valorEntero?.toDouble();

  Map<String, dynamic> toJson() {
    return {
      'reporte_id': reporteId,
      'medicion_tipo_id': medicionTipoId,
      'valor_decimal': valorDecimal,
      'valor_entero': valorEntero,
      'valor_enum': valorEnum,
    };
  }
}

/// Producto usado en un reporte.
///
/// Tabla: `pileteria.reporte_items`
class ReporteItem {

  factory ReporteItem.fromJson(Map<String, dynamic> json) {
    return ReporteItem(
      reporteId: json['reporte_id'] as int?,
      itemId: json['item_id'] as int,
      cantidadUsada: (json['cantidad_usada'] as num?)?.toDouble(),
      nombreSnapshot: json['nombre_snapshot'] as String?,
      marcaSnapshot: json['marca_snapshot'] as String?,
    );
  }
  ReporteItem({
    this.reporteId,
    required this.itemId,
    this.cantidadUsada,
    this.nombreSnapshot,
    this.marcaSnapshot,
  });

  final int? reporteId;
  final int itemId;

  /// Cantidad utilizada.
  final double? cantidadUsada;

  /// Snapshot del nombre del producto al momento.
  final String? nombreSnapshot;

  /// Snapshot de la marca al momento.
  final String? marcaSnapshot;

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

  factory ReporteTarea.fromJson(Map<String, dynamic> json) {
    return ReporteTarea(
      reporteId: json['reporte_id'] as int?,
      tareaId: json['tarea_id'] as int,
      observacion: json['observacion'] as String?,
    );
  }
  ReporteTarea({
    this.reporteId,
    required this.tareaId,
    this.observacion,
  });

  final int? reporteId;
  final int tareaId;

  /// Observación específica de la tarea.
  final String? observacion;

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

  factory ReporteImagen.fromJson(Map<String, dynamic> json) {
    return ReporteImagen(
      id: json['id'] as int?,
      reporteId: json['reporte_id'] as int?,
      url: json['url'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }
  ReporteImagen({
    this.id,
    this.reporteId,
    required this.url,
    this.createdAt,
  });

  final int? id;
  final int? reporteId;

  /// URL de la imagen en Cloudflare R2.
  final String url;

  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return {
      'reporte_id': reporteId,
      'url': url,
    };
  }
}
