import '../common/common.dart';

/// Configuración de frecuencia para tareas programadas.
///
/// Tabla: `pileteria.task_config`
class TaskConfig with Activatable implements EntityBase {
  TaskConfig({
    required this.id,
    required this.tareaId,
    this.piscinaId,
    required this.tipoFrecuencia,
    this.diasSemana,
    required this.intervalo,
    this.prioridad,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  /// FK a tarea.
  final int tareaId;

  /// FK a piscina (null = aplica a todas).
  final int? piscinaId;

  /// Tipo de frecuencia: diaria, semanal, etc.
  final TipoFrecuencia tipoFrecuencia;

  /// Días de la semana (0=dom, 1=lun...6=sab).
  final List<int>? diasSemana;

  /// Cada N unidades de tiempo.
  final int intervalo;

  /// Prioridad para ordenar alertas.
  final int? prioridad;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  factory TaskConfig.fromJson(Map<String, dynamic> json) {
    return TaskConfig(
      id: json['id'] as int,
      tareaId: json['tarea_id'] as int,
      piscinaId: json['piscina_id'] as int?,
      tipoFrecuencia: TipoFrecuencia.fromString(
        json['tipo_frecuencia'] as String? ?? 'semanal',
      ),
      diasSemana: (json['dias_semana'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),
      intervalo: json['intervalo'] as int? ?? 1,
      prioridad: json['prioridad'] as int?,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tarea_id': tareaId,
      'piscina_id': piscinaId,
      'tipo_frecuencia': tipoFrecuencia.value,
      'dias_semana': diasSemana,
      'intervalo': intervalo,
      'prioridad': prioridad,
      'activo': activo,
    };
  }
}
