import '../models/common/enums.dart';
import '../models/pileteria/tarea.dart';
import 'argentina_day.dart';

/// Cuánto lleva atrasada una tarea (o que nunca se hizo).
///
/// Es lo que devuelve [TaskSchedule.overdueOn]: `null` allí quiere decir «no
/// está atrasada».
class TaskOverdue {
  /// Atrasada [days] días (al menos 1) desde que venció.
  const TaskOverdue.days(int this.days) : assert(days >= 1);

  /// Sin ninguna ejecución registrada: está atrasada y no tiene vencimiento
  /// del cual contar días (el servidor la lista con 999).
  const TaskOverdue.never() : days = null;

  /// Días pasados desde que la tarea venció (al menos 1), o `null` si nunca
  /// se realizó.
  final int? days;

  /// La tarea no tiene ninguna ejecución registrada.
  bool get isNeverDone => days == null;

  @override
  bool operator ==(Object other) => other is TaskOverdue && other.days == days;

  @override
  int get hashCode => days.hashCode;

  @override
  String toString() =>
      isNeverDone ? 'TaskOverdue.never()' : 'TaskOverdue.days($days)';
}

/// Programación de una tarea de una piscina y su puntualidad.
///
/// Es la **única** implementación en Dart de cuándo vence una tarea y cuándo
/// está atrasada; la app de pileteros y el panel de supervisores la consumen
/// en vez de calcularlo cada uno. Su par en SQL es
/// `pileteria.get_tareas_atrasadas()` (backend-supabase#82) y las dos tienen
/// que dar lo mismo para los mismos casos.
///
/// Reglas (Decisión de Cristian, 21/12/2026, backend-supabase#82):
///
/// - Una tarea vence el día `última ejecución + período`: `diaria` +1 día,
///   `semanal` +7, `cadaXDias` +`intervalo`, `cadaXSemanas` +`intervalo` × 7,
///   `bisemanal` (en desuso) +`intervalo` × 14, `mensual` +1 mes y
///   `cadaXMeses` +`intervalo` meses (si el mes de llegada no tiene ese día,
///   vence el último, como Postgres).
/// - Los días de la semana y del mes elegidos para la tarea no cambian cuándo
///   vence.
/// - Está atrasada cuando ya pasó el día en que vencía (con 0 días vence hoy
///   y todavía no está atrasada), o cuando nunca se hizo.
/// - Sin frecuencia (opcional) o inactiva, nunca está atrasada.
///
/// Todo se cuenta en **días de calendario** del [DateTime] que se recibe: no
/// se convierte de zona ni se mira la hora. El día es el de Argentina
/// (Decisión de Cristian, 22/12/2026): la última ejecución y «hoy» se pasan
/// con [argentinaDay].
class TaskSchedule {
  const TaskSchedule({
    required this.tipoFrecuencia,
    this.intervalo = 1,
    this.ultimaEjecucion,
    this.activo = true,
  });

  /// Toma la programación de una asignación tarea↔piscina. La última
  /// ejecución de la asignación es un instante: acá se pasa a su día de
  /// Argentina con [argentinaDay].
  factory TaskSchedule.fromTareaPiscina(TareaPiscina tarea) {
    final last = tarea.ultimaEjecucion;
    return TaskSchedule(
      tipoFrecuencia: tarea.tipoFrecuencia,
      intervalo: tarea.intervalo,
      ultimaEjecucion: last == null ? null : argentinaDay(last),
      activo: tarea.activo,
    );
  }

  /// Tipo de frecuencia; `null` = tarea opcional, sin programación.
  final TipoFrecuencia? tipoFrecuencia;

  /// «Cada N» días, semanas o meses según [tipoFrecuencia].
  final int intervalo;

  /// Día de Argentina (ver [argentinaDay]) en que se hizo por última vez;
  /// `null` si nunca.
  final DateTime? ultimaEjecucion;

  /// Si la asignación está activa (soft delete).
  final bool activo;

  /// Si la tarea tiene una frecuencia que la programa.
  bool get isScheduled => tipoFrecuencia != null;

  /// Día (sin hora) en que vence la tarea, o `null` si no tiene frecuencia o
  /// nunca se hizo.
  DateTime? get dueDate {
    final tipo = tipoFrecuencia;
    final last = ultimaEjecucion;
    if (tipo == null || last == null) return null;
    switch (tipo) {
      case TipoFrecuencia.diaria:
        return _addDays(last, 1);
      case TipoFrecuencia.cadaXDias:
        return _addDays(last, intervalo);
      case TipoFrecuencia.semanal:
        return _addDays(last, 7);
      case TipoFrecuencia.cadaXSemanas:
        return _addDays(last, intervalo * 7);
      case TipoFrecuencia.bisemanal:
        return _addDays(last, intervalo * 14);
      case TipoFrecuencia.mensual:
        return _addMonths(last, 1);
      case TipoFrecuencia.cadaXMeses:
        return _addMonths(last, intervalo);
    }
  }

  /// Atraso de la tarea el día [today], o `null` si no está atrasada.
  /// [today] es un día de Argentina: `argentinaDay(DateTime.now())`.
  TaskOverdue? overdueOn(DateTime today) {
    if (!isScheduled || !activo) return null;
    final due = dueDate;
    if (due == null) return const TaskOverdue.never();
    final days = _daysBetween(today, due);
    return days >= 1 ? TaskOverdue.days(days) : null;
  }

  /// Si la tarea está atrasada el día [today] (incluye la nunca hecha).
  bool isOverdueOn(DateTime today) => overdueOn(today) != null;

  /// Días de atraso el día [today]; 0 si no está atrasada o si nunca se hizo
  /// (no tiene vencimiento del cual contar: ver [TaskOverdue.isNeverDone]).
  int daysOverdueOn(DateTime today) => overdueOn(today)?.days ?? 0;

  /// Suma [days] días de calendario (sin depender del horario de verano).
  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Suma [months] meses; si el mes de llegada no tiene ese día, toma el
  /// último (31 de enero + 1 mes = 28 o 29 de febrero).
  static DateTime _addMonths(DateTime date, int months) {
    final total = date.month - 1 + months;
    final year = date.year + total ~/ 12;
    final month = total % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
  }

  /// Días de calendario entre dos fechas (a − b), en UTC para que un cambio
  /// de hora no acorte ni alargue un día.
  static int _daysBetween(DateTime a, DateTime b) =>
      DateTime.utc(a.year, a.month, a.day)
          .difference(DateTime.utc(b.year, b.month, b.day))
          .inDays;
}
