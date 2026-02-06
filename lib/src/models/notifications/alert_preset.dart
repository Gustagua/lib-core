import 'task_alert_config.dart';

export 'task_alert_config.dart' show AlertEscalationRule;

/// Preset de configuración de alertas reutilizable.
///
/// Tabla: `notifications.alert_presets`
///
/// Los alert presets permiten crear configuraciones de alertas predefinidas
/// que se pueden aplicar a tareas individuales o en lote via task presets.
class AlertPreset {
  factory AlertPreset.fromJson(Map<String, dynamic> json) {
    return AlertPreset(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      reglas: _parseReglas(json['reglas']),
      repetirCadaHoras: json['repetir_cada_horas'] as int? ?? 24,
      activo: json['activo'] as bool? ?? true,
    );
  }

  AlertPreset({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.reglas,
    this.repetirCadaHoras = 24,
    this.activo = true,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  /// Reglas de escalamiento (mismo formato que TaskAlertConfig).
  final List<AlertEscalationRule> reglas;

  /// Horas mínimas entre re-notificaciones.
  final int repetirCadaHoras;

  final bool activo;

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'reglas': reglas.map((r) => r.toJson()).toList(),
      'repetir_cada_horas': repetirCadaHoras,
      'activo': activo,
    };
  }

  static List<AlertEscalationRule> _parseReglas(dynamic raw) {
    if (raw == null) return [];
    final list = raw is String ? [] : raw as List<dynamic>;
    return list
        .map((e) => AlertEscalationRule.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
