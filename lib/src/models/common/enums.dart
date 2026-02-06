/// Estado de la piscina según evaluación del piletero.
///
/// Corresponde al enum `pileteria.estado_piscina` en la DB.
/// Este es el estado de CALIDAD de la piscina, no el ciclo de vida del reporte.
enum EstadoReporte {
  /// Piscina en muy mal estado.
  muyMalo('muy_malo'),

  /// Piscina en mal estado.
  malo('malo'),

  /// Piscina en estado regular.
  regular('regular'),

  /// Piscina en buen estado.
  bueno('bueno'),

  /// Piscina en excelente estado.
  excelente('excelente');

  const EstadoReporte(this.value);

  /// Valor como string para serialización a DB.
  final String value;

  /// Label para display en UI.
  String get displayLabel => switch (this) {
        EstadoReporte.muyMalo => 'Muy malo',
        EstadoReporte.malo => 'Malo',
        EstadoReporte.regular => 'Regular',
        EstadoReporte.bueno => 'Bueno',
        EstadoReporte.excelente => 'Excelente',
      };

  /// Lista de todos los labels para dropdowns.
  static List<String> get allLabels =>
      EstadoReporte.values.map((e) => e.displayLabel).toList();

  /// Valor numérico para UI (0=muy_malo, 4=excelente).
  int get intValue => switch (this) {
        EstadoReporte.muyMalo => 0,
        EstadoReporte.malo => 1,
        EstadoReporte.regular => 2,
        EstadoReporte.bueno => 3,
        EstadoReporte.excelente => 4,
      };

  /// Crea desde valor numérico.
  static EstadoReporte fromInt(int value) {
    return switch (value) {
      0 => EstadoReporte.muyMalo,
      1 => EstadoReporte.malo,
      2 => EstadoReporte.regular,
      3 => EstadoReporte.bueno,
      4 => EstadoReporte.excelente,
      _ => EstadoReporte.regular,
    };
  }

  /// Parsea desde string de DB.
  static EstadoReporte fromString(String value) {
    return EstadoReporte.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EstadoReporte.regular,
    );
  }
}

/// Tipos de frecuencia para tareas programadas.
///
/// Corresponde al enum `pileteria.tipo_frecuencia` en la DB.
enum TipoFrecuencia {
  diaria('diaria'),
  cadaXDias('cada_x_dias'),
  semanal('semanal'),
  cadaXSemanas('cada_x_semanas'),
  mensual('mensual'),
  cadaXMeses('cada_x_meses'),

  /// @deprecated Usar [cadaXSemanas] con intervalo=2.
  bisemanal('bisemanal');

  const TipoFrecuencia(this.value);

  final String value;

  /// Nombre legible para mostrar en la UI.
  String get label => switch (this) {
    TipoFrecuencia.diaria => 'Diaria',
    TipoFrecuencia.cadaXDias => 'Cada X días',
    TipoFrecuencia.semanal => 'Semanal',
    TipoFrecuencia.cadaXSemanas => 'Cada X semanas',
    TipoFrecuencia.mensual => 'Mensual',
    TipoFrecuencia.cadaXMeses => 'Cada X meses',
    TipoFrecuencia.bisemanal => 'Bisemanal (deprecado)',
  };

  /// Si este tipo usa el campo `diasSemana`.
  bool get usaDiasSemana => this == semanal || this == cadaXSemanas;

  /// Si este tipo usa el campo `diaDelMes`.
  bool get usaDiaDelMes => this == mensual || this == cadaXMeses;

  /// Si este tipo usa el campo `intervalo`.
  bool get usaIntervalo =>
      this == cadaXDias || this == cadaXSemanas || this == cadaXMeses;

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
