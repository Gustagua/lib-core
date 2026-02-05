import '../common/common.dart';
import '../../mediciones/medicion_estado.dart';

/// Tipo de medición del catálogo (pH, cloro, temperatura, etc).
///
/// Tabla: `pileteria.medicion_tipos`
///
/// Define qué mediciones están disponibles y cómo calcular su estado
/// basado en rangos configurables (crítico/warning/ideal).
class MedicionTipo with Activatable implements EntityBase {
  MedicionTipo({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.unidad,
    required this.tipoValor,
    this.enumValores,
    this.valorMin,
    this.valorMax,
    this.rangos,
    this.icono,
    this.orden = 0,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MedicionTipo.fromJson(Map<String, dynamic> json) {
    return MedicionTipo(
      id: json['id'] as int,
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      unidad: json['unidad'] as String?,
      tipoValor: json['tipo_dato'] as String? ?? 'numerico',
      enumValores: (json['opciones_enum'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      valorMin: (json['valor_min'] as num?)?.toDouble(),
      valorMax: (json['valor_max'] as num?)?.toDouble(),
      rangos: MedicionRangos(
        valorMin: (json['valor_min'] as num?)?.toDouble(),
        valorMax: (json['valor_max'] as num?)?.toDouble(),
        rangoCriticoBajo: (json['rango_critico_bajo'] as num?)?.toDouble(),
        rangoWarningBajo: (json['rango_warning_bajo'] as num?)?.toDouble(),
        rangoIdealMin: (json['rango_ideal_min'] as num?)?.toDouble(),
        rangoIdealMax: (json['rango_ideal_max'] as num?)?.toDouble(),
        rangoWarningAlto: (json['rango_warning_alto'] as num?)?.toDouble(),
        rangoCriticoAlto: (json['rango_critico_alto'] as num?)?.toDouble(),
      ),
      icono: json['icono'] as String?,
      orden: (json['orden'] as int?) ?? 0,
      activo: (json['activo'] as bool?) ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final int id;

  /// Código único del tipo (ej: 'ph', 'cloro_libre', 'temperatura')
  final String codigo;

  /// Nombre para mostrar
  final String nombre;

  /// Unidad de medida (ej: 'ppm', '°C', '%')
  final String? unidad;

  /// Tipo de valor: 'numerico', 'decimal', 'integer', 'enum'
  final String tipoValor;

  /// Valores posibles si tipoValor == 'enum'
  final List<String>? enumValores;

  /// Valor mínimo permitido (para validación)
  final double? valorMin;

  /// Valor máximo permitido (para validación)
  final double? valorMax;

  /// Rangos para cálculo de estado (6 niveles de color)
  final MedicionRangos? rangos;

  /// Icono para mostrar en UI
  final String? icono;

  /// Orden de visualización
  final int orden;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  /// Verifica si es un tipo numérico.
  bool get isNumerico =>
      tipoValor == 'numerico' || tipoValor == 'decimal' || tipoValor == 'integer';

  /// Verifica si es un tipo enum.
  bool get isEnum => tipoValor == 'enum';

  /// Verifica si tiene rangos configurados.
  bool get hasRangos => rangos != null && (
      rangos!.rangoCriticoBajo != null ||
      rangos!.rangoWarningBajo != null ||
      rangos!.rangoIdealMin != null ||
      rangos!.rangoIdealMax != null ||
      rangos!.rangoWarningAlto != null ||
      rangos!.rangoCriticoAlto != null);

  /// Calcula el estado de un valor usando los rangos configurados.
  MedicionEstado calcularEstado(double? valor) {
    if (rangos == null) return MedicionEstado.sinDato;
    return MedicionEstadoUtils.calcularEstado(valor, rangos!);
  }

  /// Obtiene el texto de ayuda con el rango ideal.
  String? get helperText {
    if (!hasRangos || rangos == null) return null;
    final min = rangos!.rangoIdealMin;
    final max = rangos!.rangoIdealMax;
    if (min != null && max != null) {
      final unitStr = unidad != null ? ' $unidad' : '';
      return 'Ideal: $min - $max$unitStr';
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'unidad': unidad,
      'tipo_dato': tipoValor,
      'opciones_enum': enumValores,
      'valor_min': valorMin,
      'valor_max': valorMax,
      'rango_critico_bajo': rangos?.rangoCriticoBajo,
      'rango_warning_bajo': rangos?.rangoWarningBajo,
      'rango_ideal_min': rangos?.rangoIdealMin,
      'rango_ideal_max': rangos?.rangoIdealMax,
      'rango_warning_alto': rangos?.rangoWarningAlto,
      'rango_critico_alto': rangos?.rangoCriticoAlto,
      'icono': icono,
      'orden': orden,
      'activo': activo,
    };
  }
}
