// packages/core/lib/src/models/pileteria/ingreso.dart
//
// Modelo de ingreso/visita de piletero.
// Representa entradas y salidas en la tabla pileteria.ingresos.

import 'package:equatable/equatable.dart';

/// Tipo de registro de ingreso.
enum IngresoTipo {
  entrada,
  salida;

  static IngresoTipo fromString(String value) {
    return IngresoTipo.values.firstWhere(
      (e) => e.name == value,
      orElse: () => IngresoTipo.entrada,
    );
  }
}

/// Modelo de ingreso/visita de un piletero a una cuenta.
///
/// Representa un registro de entrada o salida en pileteria.ingresos.
/// El par entrada-salida se vincula por el mismo visita_id.
class Ingreso extends Equatable {
  const Ingreso({
    required this.id,
    required this.visitaId,
    required this.pileteroId,
    required this.cuentaId,
    required this.tipo,
    required this.timestamp,
    this.latitud,
    this.longitud,
    this.observacion,
    this.registradoOffline = false,
    this.createdAt,
  });

  /// Crea desde JSON de Supabase.
  factory Ingreso.fromJson(Map<String, dynamic> json) {
    return Ingreso(
      id: json['id'] as String,
      visitaId: json['visita_id'] as String,
      pileteroId: json['piletero_id'] as String,
      cuentaId: json['cuenta_id'] as String,
      tipo: IngresoTipo.fromString(json['tipo'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      observacion: json['observacion'] as String?,
      registradoOffline: json['registrado_offline'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// ID único del registro (UUID).
  final String id;

  /// ID de la visita (compartido entre entrada y salida).
  final String visitaId;

  /// ID del piletero.
  final String pileteroId;

  /// ID de la cuenta (hotel/cliente).
  final String cuentaId;

  /// Tipo de registro (entrada o salida).
  final IngresoTipo tipo;

  /// Timestamp del registro.
  final DateTime timestamp;

  /// Ubicación GPS (latitud).
  final double? latitud;

  /// Ubicación GPS (longitud).
  final double? longitud;

  /// Observación opcional.
  final String? observacion;

  /// Si fue registrado offline y sincronizado después.
  final bool registradoOffline;

  /// Fecha de creación en el servidor.
  final DateTime? createdAt;

  /// Si tiene ubicación GPS.
  bool get hasLocation => latitud != null && longitud != null;

  /// Si es una entrada.
  bool get isEntrada => tipo == IngresoTipo.entrada;

  /// Si es una salida.
  bool get isSalida => tipo == IngresoTipo.salida;

  /// Copia con modificaciones.
  Ingreso copyWith({
    String? id,
    String? visitaId,
    String? pileteroId,
    String? cuentaId,
    IngresoTipo? tipo,
    DateTime? timestamp,
    double? latitud,
    double? longitud,
    String? observacion,
    bool? registradoOffline,
    DateTime? createdAt,
  }) {
    return Ingreso(
      id: id ?? this.id,
      visitaId: visitaId ?? this.visitaId,
      pileteroId: pileteroId ?? this.pileteroId,
      cuentaId: cuentaId ?? this.cuentaId,
      tipo: tipo ?? this.tipo,
      timestamp: timestamp ?? this.timestamp,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      observacion: observacion ?? this.observacion,
      registradoOffline: registradoOffline ?? this.registradoOffline,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convierte a JSON para Supabase.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'visita_id': visitaId,
      'piletero_id': pileteroId,
      'cuenta_id': cuentaId,
      'tipo': tipo.name,
      'timestamp': timestamp.toIso8601String(),
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (observacion != null) 'observacion': observacion,
      'registrado_offline': registradoOffline,
    };
  }

  @override
  List<Object?> get props => [
        id,
        visitaId,
        pileteroId,
        cuentaId,
        tipo,
        timestamp,
        latitud,
        longitud,
        observacion,
        registradoOffline,
        createdAt,
      ];
}

/// Representa una visita completa (entrada + salida opcional).
///
/// Útil para mostrar en listas y calcular duraciones.
class Visita extends Equatable {
  const Visita({
    required this.id,
    required this.entrada,
    this.salida,
  });

  /// ID de la visita.
  final String id;

  /// Registro de entrada.
  final Ingreso entrada;

  /// Registro de salida (null si aún está activa).
  final Ingreso? salida;

  /// ID del piletero.
  String get pileteroId => entrada.pileteroId;

  /// ID de la cuenta.
  String get cuentaId => entrada.cuentaId;

  /// Si la visita está activa (sin salida).
  bool get isActiva => salida == null;

  /// Duración de la visita.
  Duration get duracion {
    final end = salida?.timestamp ?? DateTime.now();
    return end.difference(entrada.timestamp);
  }

  /// Duración formateada (ej: "2h 30m").
  String get duracionFormateada {
    final d = duracion;
    if (d.inHours > 0) {
      return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    }
    return '${d.inMinutes}m';
  }

  @override
  List<Object?> get props => [id, entrada, salida];
}
