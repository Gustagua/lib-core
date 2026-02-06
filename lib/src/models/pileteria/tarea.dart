import '../common/common.dart';

/// Tarea de mantenimiento (catálogo).
///
/// Tabla: `pileteria.tareas`
class Tarea with Activatable implements EntityBase {

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      instrucciones: json['instrucciones'] as String?,
      orden: json['orden'] as int? ?? 0,
      requiereFoto: json['requiere_foto'] as bool? ?? false,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  Tarea({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.instrucciones,
    required this.orden,
    required this.requiereFoto,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  /// Instrucciones detalladas para el piletero.
  final String? instrucciones;

  /// Orden de visualización.
  final int orden;

  /// Si la tarea requiere adjuntar foto.
  final bool requiereFoto;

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
      'instrucciones': instrucciones,
      'orden': orden,
      'requiere_foto': requiereFoto,
      'activo': activo,
    };
  }
}

/// Asignación de tarea a piscina con configuración de frecuencia.
///
/// Tabla: `pileteria.tareas_piscina`
/// 
/// Unifica la asignación tarea↔piscina con la configuración de frecuencia
/// (antes separada en `task_config`).
class TareaPiscina {

  factory TareaPiscina.fromJson(Map<String, dynamic> json) {
    final tipoFrecuenciaStr = json['tipo_frecuencia'] as String?;
    
    return TareaPiscina(
      tareaId: json['tarea_id'] as int,
      piscinaId: json['piscina_id'] as int,
      obligatorio: json['obligatorio'] as bool? ?? false,
      // Campos de frecuencia (antes en task_config)
      tipoFrecuencia: tipoFrecuenciaStr != null
          ? TipoFrecuencia.fromString(tipoFrecuenciaStr)
          : null,
      diasSemana: (json['dias_semana'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),
      intervalo: json['intervalo'] as int? ?? 1,
      diaDelMes: json['dia_del_mes'] as int?,
      prioridad: json['prioridad'] as int?,
      ultimaEjecucion: json['ultima_ejecucion'] != null
          ? DateTime.parse(json['ultima_ejecucion'] as String)
          : null,
      activo: json['activo'] as bool? ?? true,
    );
  }
  
  TareaPiscina({
    required this.tareaId,
    required this.piscinaId,
    required this.obligatorio,
    this.tipoFrecuencia,
    this.diasSemana,
    this.intervalo = 1,
    this.diaDelMes,
    this.prioridad,
    this.ultimaEjecucion,
    this.activo = true,
  });

  final int tareaId;
  final int piscinaId;

  /// Si es obligatoria en cada visita.
  final bool obligatorio;

  // ═══════════════════════════════════════════════════════════════════════════
  // CAMPOS DE FRECUENCIA (migrados de task_config)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Tipo de frecuencia programada.
  /// NULL = tarea opcional, sin programación.
  final TipoFrecuencia? tipoFrecuencia;

  /// Días de la semana en que aplica (0=dom, 1=lun...6=sab).
  /// Usado para frecuencias semanal/cada_x_semanas.
  final List<int>? diasSemana;

  /// Cada N unidades de la frecuencia.
  /// Ej: tipo=cada_x_dias, intervalo=3 → cada 3 días.
  final int intervalo;

  /// Día del mes para frecuencias mensual/cada_x_meses (1-31).
  /// Si es > días del mes, se usa el último día.
  final int? diaDelMes;

  /// Prioridad para ordenar alertas (menor = más urgente).
  final int? prioridad;

  /// Timestamp de la última vez que se realizó esta tarea en esta piscina.
  /// Se actualiza automáticamente via trigger cuando se inserta en reporte_tareas.
  final DateTime? ultimaEjecucion;

  /// Soft delete.
  final bool activo;

  // ═══════════════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  /// True si la tarea tiene frecuencia programada.
  bool get tieneProgramacion => tipoFrecuencia != null;

  /// Días desde la última ejecución (o null si nunca se ejecutó).
  int? get diasDesdeUltimaEjecucion {
    if (ultimaEjecucion == null) return null;
    return DateTime.now().difference(ultimaEjecucion!).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'tarea_id': tareaId,
      'piscina_id': piscinaId,
      'obligatorio': obligatorio,
      'tipo_frecuencia': tipoFrecuencia?.value,
      'dias_semana': diasSemana,
      'intervalo': intervalo,
      'dia_del_mes': diaDelMes,
      'prioridad': prioridad,
      'ultima_ejecucion': ultimaEjecucion?.toIso8601String(),
      'activo': activo,
    };
  }
}
