/// Configuración de alertas/notificaciones para una tarea asignada a una piscina.
///
/// Tabla: `notifications.task_notification_config`
///
/// Contiene campos duplicados de frecuencia (sync via triggers desde
/// `pileteria.tareas_piscina`) para que el batch de notificaciones y
/// GPG Mobile puedan evaluar atrasos sin joins cross-schema.
class TaskAlertConfig {
  factory TaskAlertConfig.fromJson(Map<String, dynamic> json) {
    return TaskAlertConfig(
      id: json['id'] as int,
      tareaPiscinaId: json['tarea_piscina_id'] as int,
      enabled: json['enabled'] as bool? ?? true,
      reglas: _parseReglas(json['reglas']),
      alertPresetId: json['alert_preset_id'] as int?,
      // Campos duplicados (read-only, sync via trigger)
      tipoFrecuencia: json['tipo_frecuencia'] as String?,
      intervalo: json['intervalo'] as int? ?? 1,
      diasSemana: (json['dias_semana'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList(),
      diaDelMes: json['dia_del_mes'] as int?,
      ultimaEjecucion: json['ultima_ejecucion'] != null
          ? DateTime.parse(json['ultima_ejecucion'] as String)
          : null,
    );
  }

  TaskAlertConfig({
    required this.id,
    required this.tareaPiscinaId,
    required this.enabled,
    required this.reglas,
    this.alertPresetId,
    this.tipoFrecuencia,
    this.intervalo = 1,
    this.diasSemana,
    this.diaDelMes,
    this.ultimaEjecucion,
  });

  final int id;
  final int tareaPiscinaId;

  /// Si las notificaciones están habilitadas para esta tarea-piscina.
  final bool enabled;

  /// Reglas de escalamiento por días de atraso.
  final List<AlertEscalationRule> reglas;

  /// ID del alert preset del que heredó la configuración (informativo).
  final int? alertPresetId;

  // ═══════════════════════════════════════════════════════════════════════════
  // CAMPOS DUPLICADOS (read-only, sincronizados via triggers)
  // ═══════════════════════════════════════════════════════════════════════════

  /// Tipo de frecuencia (duplicado de tareas_piscina).
  final String? tipoFrecuencia;

  /// Intervalo de repetición (duplicado de tareas_piscina).
  final int intervalo;

  /// Días de semana (duplicado de tareas_piscina).
  final List<int>? diasSemana;

  /// Día del mes (duplicado de tareas_piscina).
  final int? diaDelMes;

  /// Última ejecución (duplicado de tareas_piscina).
  final DateTime? ultimaEjecucion;

  /// Convierte a JSON para enviar a Supabase.
  /// Solo incluye campos editables (no los duplicados).
  Map<String, dynamic> toJson() {
    return {
      'tarea_piscina_id': tareaPiscinaId,
      'enabled': enabled,
      'reglas': reglas.map((r) => r.toJson()).toList(),
      'alert_preset_id': alertPresetId,
    };
  }

  /// Parsea las reglas desde JSONB (puede ser String o List).
  static List<AlertEscalationRule> _parseReglas(dynamic raw) {
    if (raw == null) return [];
    final list = raw is String ? [] : raw as List<dynamic>;
    return list
        .map((e) => AlertEscalationRule.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

/// Regla de escalamiento de alertas.
///
/// Define qué destinatarios y canales usar según los días de atraso.
class AlertEscalationRule {
  factory AlertEscalationRule.fromJson(Map<String, dynamic> json) {
    return AlertEscalationRule(
      diasAtrasoMin: json['dias_atraso_min'] as int,
      diasAtrasoMax: json['dias_atraso_max'] as int?,
      destinatarios: (json['destinatarios'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      canales: (json['canales'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      repetirCadaHoras: json['repetir_cada_horas'] as int?,
    );
  }

  AlertEscalationRule({
    required this.diasAtrasoMin,
    this.diasAtrasoMax,
    required this.destinatarios,
    required this.canales,
    this.repetirCadaHoras,
  });

  /// Días de atraso mínimo para que aplique esta regla.
  final int diasAtrasoMin;

  /// Días de atraso máximo (null = sin límite / sin terminación).
  final int? diasAtrasoMax;

  /// Roles a notificar: 'piletero', 'supervisor', 'admin'.
  final List<String> destinatarios;

  /// Canales: 'inapp', 'push', 'whatsapp', 'email', 'sms'.
  final List<String> canales;

  /// Horas entre re-notificaciones para esta regla.
  /// null = notificar solo una vez (no re-notificar).
  final int? repetirCadaHoras;

  Map<String, dynamic> toJson() {
    return {
      'dias_atraso_min': diasAtrasoMin,
      'dias_atraso_max': diasAtrasoMax,
      'destinatarios': destinatarios,
      'canales': canales,
      'repetir_cada_horas': repetirCadaHoras,
    };
  }
}
