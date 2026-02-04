import 'package:flutter/material.dart';

/// Estados posibles de una medición basados en rangos configurados.
///
/// Se usa para visualización por colores en toda la plataforma.
enum MedicionEstado {
  /// Sin valor o medición no aplica
  sinDato,

  /// Valor por debajo del rango crítico bajo (ROJO)
  criticoBajo,

  /// Valor entre crítico y warning bajo (NARANJA)
  warningBajo,

  /// Valor dentro del rango ideal (VERDE)
  ideal,

  /// Valor entre ideal y crítico alto (NARANJA)
  warningAlto,

  /// Valor por encima del rango crítico alto (ROJO)
  criticoAlto,

  /// Medición sin rangos configurados
  sinRango,
}

/// Configuración de rangos para una medición.
///
/// Permite calcular el estado visual de un valor medido.
class MedicionRangos {

  /// Crea desde un Map (compatible con JSON de Supabase)
  factory MedicionRangos.fromJson(Map<String, dynamic> json) {
    return MedicionRangos(
      valorMin: (json['valor_min'] as num?)?.toDouble(),
      valorMax: (json['valor_max'] as num?)?.toDouble(),
      rangoCriticoBajo: (json['rango_critico_bajo'] as num?)?.toDouble(),
      rangoWarningBajo: (json['rango_warning_bajo'] as num?)?.toDouble(),
      rangoIdealMin: (json['rango_ideal_min'] as num?)?.toDouble(),
      rangoIdealMax: (json['rango_ideal_max'] as num?)?.toDouble(),
      rangoWarningAlto: (json['rango_warning_alto'] as num?)?.toDouble(),
      rangoCriticoAlto: (json['rango_critico_alto'] as num?)?.toDouble(),
    );
  }
  const MedicionRangos({
    this.valorMin,
    this.valorMax,
    this.rangoCriticoBajo,
    this.rangoWarningBajo,
    this.rangoIdealMin,
    this.rangoIdealMax,
    this.rangoWarningAlto,
    this.rangoCriticoAlto,
  });

  /// Límite mínimo absoluto de validación
  final double? valorMin;

  /// Límite máximo absoluto de validación
  final double? valorMax;

  /// Valores menores a este son CRÍTICO BAJO (rojo)
  final double? rangoCriticoBajo;

  /// Valores menores a este (pero >= critico) son WARNING BAJO (naranja)
  final double? rangoWarningBajo;

  /// Inicio del rango IDEAL (verde)
  final double? rangoIdealMin;

  /// Fin del rango IDEAL (verde)
  final double? rangoIdealMax;

  /// Valores mayores a este (pero <= critico) son WARNING ALTO (naranja)
  final double? rangoWarningAlto;

  /// Valores mayores a este son CRÍTICO ALTO (rojo)
  final double? rangoCriticoAlto;

  /// Verifica si el valor está dentro de los límites de validación
  bool isValid(double value) {
    if (valorMin != null && value < valorMin!) return false;
    if (valorMax != null && value > valorMax!) return false;
    return true;
  }

  /// Verifica si tiene rangos de estado configurados
  bool get hasRangos =>
      rangoCriticoBajo != null ||
      rangoWarningBajo != null ||
      rangoIdealMin != null ||
      rangoIdealMax != null ||
      rangoWarningAlto != null ||
      rangoCriticoAlto != null;

  /// Convierte a JSON para serialización.
  Map<String, dynamic> toJson() {
    return {
      if (valorMin != null) 'valor_min': valorMin,
      if (valorMax != null) 'valor_max': valorMax,
      if (rangoCriticoBajo != null) 'rango_critico_bajo': rangoCriticoBajo,
      if (rangoWarningBajo != null) 'rango_warning_bajo': rangoWarningBajo,
      if (rangoIdealMin != null) 'rango_ideal_min': rangoIdealMin,
      if (rangoIdealMax != null) 'rango_ideal_max': rangoIdealMax,
      if (rangoWarningAlto != null) 'rango_warning_alto': rangoWarningAlto,
      if (rangoCriticoAlto != null) 'rango_critico_alto': rangoCriticoAlto,
    };
  }
}

/// Utilidades para calcular y visualizar estados de mediciones.
///
/// Puede usarse en GPG Mobile, VPG Web, y cualquier otra app de la plataforma.
class MedicionEstadoUtils {
  MedicionEstadoUtils._();

  /// Calcula el estado de una medición basado en rangos configurados.
  ///
  /// ```dart
  /// final estado = MedicionEstadoUtils.calcularEstado(
  ///   7.4,  // valor de pH
  ///   MedicionRangos(
  ///     rangoCriticoBajo: 6.8,
  ///     rangoWarningBajo: 7.0,
  ///     rangoIdealMin: 7.2,
  ///     rangoIdealMax: 7.6,
  ///     rangoWarningAlto: 7.8,
  ///     rangoCriticoAlto: 8.0,
  ///   ),
  /// ); // MedicionEstado.ideal
  /// ```
  static MedicionEstado calcularEstado(double? valor, MedicionRangos rangos) {
    if (valor == null) return MedicionEstado.sinDato;
    if (!rangos.hasRangos) return MedicionEstado.sinRango;

    // Crítico bajo
    if (rangos.rangoCriticoBajo != null && valor < rangos.rangoCriticoBajo!) {
      return MedicionEstado.criticoBajo;
    }

    // Crítico alto
    if (rangos.rangoCriticoAlto != null && valor > rangos.rangoCriticoAlto!) {
      return MedicionEstado.criticoAlto;
    }

    // Warning bajo
    if (rangos.rangoWarningBajo != null && valor < rangos.rangoWarningBajo!) {
      return MedicionEstado.warningBajo;
    }

    // Warning alto
    if (rangos.rangoWarningAlto != null && valor > rangos.rangoWarningAlto!) {
      return MedicionEstado.warningAlto;
    }

    // Ideal (si está en rango)
    if (rangos.rangoIdealMin != null && rangos.rangoIdealMax != null) {
      if (valor >= rangos.rangoIdealMin! && valor <= rangos.rangoIdealMax!) {
        return MedicionEstado.ideal;
      }
      // Entre warning e ideal
      if (valor < rangos.rangoIdealMin!) return MedicionEstado.warningBajo;
      if (valor > rangos.rangoIdealMax!) return MedicionEstado.warningAlto;
    }

    return MedicionEstado.sinRango;
  }

  /// Obtiene el color asociado a un estado.
  ///
  /// Colores consistentes en toda la plataforma:
  /// - Crítico: Rojo
  /// - Warning: Naranja
  /// - Ideal: Verde
  /// - Sin dato: Gris
  static Color colorFromEstado(MedicionEstado estado) {
    return switch (estado) {
      MedicionEstado.sinDato => Colors.grey,
      MedicionEstado.criticoBajo => Colors.red,
      MedicionEstado.criticoAlto => Colors.red,
      MedicionEstado.warningBajo => Colors.orange,
      MedicionEstado.warningAlto => Colors.orange,
      MedicionEstado.ideal => Colors.green,
      MedicionEstado.sinRango => Colors.grey.shade600,
    };
  }

  /// Obtiene el color para un valor dado sus rangos.
  ///
  /// Atajo para `colorFromEstado(calcularEstado(valor, rangos))`.
  static Color colorFromValor(double? valor, MedicionRangos rangos) {
    return colorFromEstado(calcularEstado(valor, rangos));
  }

  /// Obtiene el ícono asociado a un estado.
  static IconData iconFromEstado(MedicionEstado estado) {
    return switch (estado) {
      MedicionEstado.sinDato => Icons.remove_circle_outline,
      MedicionEstado.criticoBajo => Icons.arrow_downward,
      MedicionEstado.criticoAlto => Icons.arrow_upward,
      MedicionEstado.warningBajo => Icons.trending_down,
      MedicionEstado.warningAlto => Icons.trending_up,
      MedicionEstado.ideal => Icons.check_circle,
      MedicionEstado.sinRango => Icons.help_outline,
    };
  }

  /// Obtiene texto descriptivo del estado.
  static String textoFromEstado(MedicionEstado estado) {
    return switch (estado) {
      MedicionEstado.sinDato => 'Sin dato',
      MedicionEstado.criticoBajo => 'Crítico (bajo)',
      MedicionEstado.criticoAlto => 'Crítico (alto)',
      MedicionEstado.warningBajo => 'Atención (bajo)',
      MedicionEstado.warningAlto => 'Atención (alto)',
      MedicionEstado.ideal => 'Ideal',
      MedicionEstado.sinRango => 'Sin rango',
    };
  }

  /// Convierte string de DB a enum.
  static MedicionEstado fromDbString(String? dbEstado) {
    return switch (dbEstado) {
      'critico_bajo' => MedicionEstado.criticoBajo,
      'critico_alto' => MedicionEstado.criticoAlto,
      'warning_bajo' => MedicionEstado.warningBajo,
      'warning_alto' => MedicionEstado.warningAlto,
      'ideal' => MedicionEstado.ideal,
      'sin_rango' => MedicionEstado.sinRango,
      _ => MedicionEstado.sinDato,
    };
  }

  /// Convierte enum a string de DB.
  static String toDbString(MedicionEstado estado) {
    return switch (estado) {
      MedicionEstado.sinDato => 'sin_dato',
      MedicionEstado.criticoBajo => 'critico_bajo',
      MedicionEstado.criticoAlto => 'critico_alto',
      MedicionEstado.warningBajo => 'warning_bajo',
      MedicionEstado.warningAlto => 'warning_alto',
      MedicionEstado.ideal => 'ideal',
      MedicionEstado.sinRango => 'sin_rango',
    };
  }
}

/// Estados de piscina (evaluación general del legacy).
///
/// Escala de 5 niveles usada en reportes para evaluar estado general.
enum EstadoPiscina {
  muyMalo(0, 'Muy malo', Colors.redAccent),
  malo(1, 'Malo', Colors.deepOrangeAccent),
  regular(2, 'Regular', Colors.orangeAccent),
  bueno(3, 'Bueno', Colors.lightGreen),
  excelente(4, 'Excelente', Colors.greenAccent);

  const EstadoPiscina(this.valor, this.texto, this.color);

  /// Valor numérico (0-4) para DB
  final int valor;

  /// Texto descriptivo para UI
  final String texto;

  /// Color asociado
  final Color color;

  /// Obtiene estado desde valor numérico
  static EstadoPiscina? fromValor(int? valor) {
    if (valor == null) return null;
    return EstadoPiscina.values.firstWhere(
      (e) => e.valor == valor,
      orElse: () => EstadoPiscina.regular,
    );
  }

  /// Obtiene estado desde string de enum (DB)
  static EstadoPiscina? fromString(String? str) {
    if (str == null) return null;
    return switch (str) {
      'muy_malo' => EstadoPiscina.muyMalo,
      'malo' => EstadoPiscina.malo,
      'regular' => EstadoPiscina.regular,
      'bueno' => EstadoPiscina.bueno,
      'excelente' => EstadoPiscina.excelente,
      _ => null,
    };
  }

  /// Convierte a string para DB
  String toDbString() {
    return switch (this) {
      EstadoPiscina.muyMalo => 'muy_malo',
      EstadoPiscina.malo => 'malo',
      EstadoPiscina.regular => 'regular',
      EstadoPiscina.bueno => 'bueno',
      EstadoPiscina.excelente => 'excelente',
    };
  }
}
