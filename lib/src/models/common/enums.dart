/// Estados del ciclo de vida de un reporte.
///
/// Corresponde al enum `pileteria.estado_reporte` en la DB.
enum EstadoReporte {
  /// Draft local, no sincronizado.
  borrador('borrador'),

  /// Subido por piletero, pendiente revisión.
  enviado('enviado'),

  /// Marcado con observaciones por revisor.
  observado('observado'),

  /// Aprobado por revisor.
  aprobado('aprobado');

  const EstadoReporte(this.value);

  /// Valor como string para serialización a DB.
  final String value;

  /// Parsea desde string de DB.
  static EstadoReporte fromString(String value) {
    return EstadoReporte.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EstadoReporte.borrador,
    );
  }
}

/// Tipos de frecuencia para tareas programadas.
///
/// Corresponde al enum `pileteria.tipo_frecuencia` en la DB.
enum TipoFrecuencia {
  diaria('diaria'),
  semanal('semanal'),
  bisemanal('bisemanal'),
  mensual('mensual');

  const TipoFrecuencia(this.value);

  final String value;

  static TipoFrecuencia fromString(String value) {
    return TipoFrecuencia.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TipoFrecuencia.semanal,
    );
  }
}

/// Tipos de cuenta de cliente.
///
/// Corresponde al enum `clients.tipo_cuenta` en la DB.
enum TipoCuenta {
  /// Cliente persona física.
  individual('individual'),

  /// Cliente empresa (hoteles, complejos).
  empresa('empresa'),

  /// Gustagua interno (para almacenes propios).
  interno('interno');

  const TipoCuenta(this.value);

  final String value;

  static TipoCuenta fromString(String value) {
    return TipoCuenta.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TipoCuenta.individual,
    );
  }
}
