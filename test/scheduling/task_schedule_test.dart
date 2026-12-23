// test/scheduling/task_schedule_test.dart
//
// Tests de TaskSchedule: cuándo vence una tarea y cuándo está atrasada.
//
// Los casos por tipo son los MISMOS que usa el test pgTAP de la función SQL
// `pileteria.get_tareas_atrasadas()` (backend-supabase:
// supabase/tests/9g_tareas_atrasadas_frecuencias.sql, backend-supabase#82): en cada
// tipo se prueba el borde, el último día que todavía no está atrasada y el primero
// en que sí. Acá "hoy" es fijo (22/12/2026) y las fechas son absolutas; en pgTAP
// son relativas a CURRENT_DATE. Los dos tienen que dar lo mismo (los casos de fin de mes y
// de año se agregan del lado SQL en el issue derivado).

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

/// Un caso de la tabla: la tarea, el día de hoy y el atraso esperado
/// (`null` = no figura entre las atrasadas).
class _Case {
  const _Case(
    this.description,
    this.tipo,
    this.intervalo,
    this.ultima,
    this.today,
    this.expected,
  );

  final String description;
  final TipoFrecuencia tipo;
  final int intervalo;
  final DateTime? ultima;
  final DateTime today;
  final TaskOverdue? expected;
}

final _hoy = DateTime(2026, 12, 22);

/// Hace [n] días respecto de [_hoy], a las 14:00 (la hora no cuenta).
DateTime _ago(int n) => DateTime(2026, 12, 22 - n, 14);

TaskOverdue _days(int n) => TaskOverdue.days(n);

final _cases = <_Case>[
  // ---- diaria: vence el día siguiente a su última ejecución
  _Case('diaria hecha hoy: no figura', TipoFrecuencia.diaria, 1, _ago(0), _hoy,
      null),
  _Case('diaria hecha ayer: vence hoy (0 días), no figura',
      TipoFrecuencia.diaria, 1, _ago(1), _hoy, null),
  _Case('diaria hecha anteayer: 1 día de atraso', TipoFrecuencia.diaria, 1,
      _ago(2), _hoy, _days(1)),
  _Case('diaria hecha hace 5 días: 4 días de atraso', TipoFrecuencia.diaria, 1,
      _ago(5), _hoy, _days(4)),
  // ---- cada_x_dias
  _Case('cada 3 días, hecha hace 3: vence hoy, no figura',
      TipoFrecuencia.cadaXDias, 3, _ago(3), _hoy, null),
  _Case('cada 3 días, hecha hace 4: 1 día de atraso', TipoFrecuencia.cadaXDias,
      3, _ago(4), _hoy, _days(1)),
  _Case('cada 3 días, hecha hace 10: 7 días de atraso',
      TipoFrecuencia.cadaXDias, 3, _ago(10), _hoy, _days(7)),
  // ---- semanal
  _Case('semanal, hecha hace 7: vence hoy, no figura', TipoFrecuencia.semanal,
      1, _ago(7), _hoy, null),
  _Case('semanal, hecha hace 8: 1 día de atraso', TipoFrecuencia.semanal, 1,
      _ago(8), _hoy, _days(1)),
  _Case('semanal, hecha hace 14: 7 días de atraso', TipoFrecuencia.semanal, 1,
      _ago(14), _hoy, _days(7)),
  // ---- cada_x_semanas
  _Case('cada 2 semanas, hecha hace 14: vence hoy, no figura',
      TipoFrecuencia.cadaXSemanas, 2, _ago(14), _hoy, null),
  _Case('cada 2 semanas, hecha hace 15: 1 día de atraso',
      TipoFrecuencia.cadaXSemanas, 2, _ago(15), _hoy, _days(1)),
  _Case('cada 2 semanas, hecha hace 20: 6 días de atraso',
      TipoFrecuencia.cadaXSemanas, 2, _ago(20), _hoy, _days(6)),
  // ---- bisemanal (deprecado): intervalo × 14 días
  _Case('bisemanal, hecha hace 14: vence hoy, no figura',
      TipoFrecuencia.bisemanal, 1, _ago(14), _hoy, null),
  _Case('bisemanal, hecha hace 15: 1 día de atraso', TipoFrecuencia.bisemanal,
      1, _ago(15), _hoy, _days(1)),
  _Case('bisemanal, hecha hace 21: 7 días de atraso', TipoFrecuencia.bisemanal,
      1, _ago(21), _hoy, _days(7)),
  // ---- mensual
  _Case('mensual, hecha el 1/12: vence el 1/1, no figura',
      TipoFrecuencia.mensual, 1, DateTime(2026, 12, 1), _hoy, null),
  _Case('mensual, hecha el 1/11: venció el 1/12, 21 días',
      TipoFrecuencia.mensual, 1, DateTime(2026, 11, 1), _hoy, _days(21)),
  _Case('mensual, hecha el 10/10: venció el 10/11, 42 días',
      TipoFrecuencia.mensual, 1, DateTime(2026, 10, 10), _hoy, _days(42)),
  // ---- cada_x_meses
  _Case('cada 2 meses, hecha el 1/11: vence el 1/1, no figura',
      TipoFrecuencia.cadaXMeses, 2, DateTime(2026, 11, 1), _hoy, null),
  _Case('cada 2 meses, hecha el 1/10: venció el 1/12, 21 días',
      TipoFrecuencia.cadaXMeses, 2, DateTime(2026, 10, 1), _hoy, _days(21)),
  // ---- nunca hecha: atrasada sin días
  _Case('nunca hecha: atrasada sin número de días', TipoFrecuencia.cadaXDias, 5,
      null, _hoy, const TaskOverdue.never()),
  // ---- fin de mes: si el mes de llegada no tiene ese día, vence el último
  _Case(
      'mensual, hecha el 31/1/2026: vence el 28/2; el 1/3 lleva 1 día',
      TipoFrecuencia.mensual,
      1,
      DateTime(2026, 1, 31),
      DateTime(2026, 3, 1),
      _days(1)),
  _Case(
      'mensual, hecha el 31/1/2026: el 28/2 vence hoy, no figura',
      TipoFrecuencia.mensual,
      1,
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
      null),
  _Case(
      'mensual, hecha el 31/1/2024 (bisiesto): vence el 29/2; el 2/3 lleva 2 días',
      TipoFrecuencia.mensual,
      1,
      DateTime(2024, 1, 31),
      DateTime(2024, 3, 2),
      _days(2)),
  _Case(
      'cada 3 meses, hecha el 30/11/2026: vence el 28/2/2027',
      TipoFrecuencia.cadaXMeses,
      3,
      DateTime(2026, 11, 30),
      DateTime(2027, 2, 28),
      null),
  _Case(
      'cada 12 meses, hecha el 31/12/2025: vence el 31/12/2026',
      TipoFrecuencia.cadaXMeses,
      12,
      DateTime(2025, 12, 31),
      DateTime(2027, 1, 2),
      _days(2)),
  // ---- cambio de año y días de calendario
  _Case(
      'diaria hecha el 31/12: vence el 1/1; el 3/1 lleva 2 días',
      TipoFrecuencia.diaria,
      1,
      DateTime(2026, 12, 31, 23, 59),
      DateTime(2027, 1, 3),
      _days(2)),
  _Case(
      'hoy a las 00:01 cuenta igual que a las 23:59',
      TipoFrecuencia.diaria,
      1,
      DateTime(2026, 12, 20, 23, 59),
      DateTime(2026, 12, 22, 0, 1),
      _days(1)),
];

void main() {
  group('[SCHEDULE] TaskSchedule tabla de casos', () {
    test('la tabla tiene al menos 20 casos', () {
      expect(_cases.length, greaterThanOrEqualTo(20));
    });

    for (final c in _cases) {
      test(c.description, () {
        final schedule = TaskSchedule(
          tipoFrecuencia: c.tipo,
          intervalo: c.intervalo,
          ultimaEjecucion: c.ultima,
        );
        expect(schedule.overdueOn(c.today), c.expected);
        expect(schedule.isOverdueOn(c.today), c.expected != null);
        expect(schedule.daysOverdueOn(c.today), c.expected?.days ?? 0);
      });
    }
  });

  group('[SCHEDULE] TaskSchedule dueDate', () {
    test('es el día (sin hora) de última ejecución + período', () {
      const diaria = TaskSchedule(tipoFrecuencia: TipoFrecuencia.diaria);
      expect(diaria.dueDate, isNull, reason: 'nunca hecha: sin vencimiento');
      final hecha = TaskSchedule(
        tipoFrecuencia: TipoFrecuencia.semanal,
        ultimaEjecucion: DateTime(2026, 12, 1, 18, 30),
      );
      expect(hecha.dueDate, DateTime(2026, 12, 8));
    });

    test('un cambio de horario de verano no corre el día', () {
      // En el hemisferio norte el reloj se adelanta el 29/3/2026: +1 día sigue
      // siendo el día siguiente de calendario.
      final schedule = TaskSchedule(
        tipoFrecuencia: TipoFrecuencia.diaria,
        ultimaEjecucion: DateTime(2026, 3, 28, 23, 30),
      );
      expect(schedule.dueDate, DateTime(2026, 3, 29));
    });

    test('los días de la semana y del mes de la tarea no cambian cuándo vence',
        () {
      final tarea = TareaPiscina(
        tareaId: 1,
        piscinaId: 1,
        obligatorio: false,
        tipoFrecuencia: TipoFrecuencia.semanal,
        diasSemana: const [1, 3, 5],
        diaDelMes: 15,
        // Mediodía de Argentina: es un instante, no un día.
        ultimaEjecucion: DateTime.utc(2026, 12, 14, 15),
      );
      expect(
          TaskSchedule.fromTareaPiscina(tarea).dueDate, DateTime(2026, 12, 21));
    });
  });

  group('[SCHEDULE] TaskSchedule sin atraso posible', () {
    test('sin frecuencia (opcional) nunca está atrasada, ni nunca hecha', () {
      const opcional = TaskSchedule(tipoFrecuencia: null);
      expect(opcional.isScheduled, isFalse);
      expect(opcional.dueDate, isNull);
      expect(opcional.overdueOn(_hoy), isNull);
      final hechaHaceMucho = TaskSchedule(
        tipoFrecuencia: null,
        ultimaEjecucion: DateTime(2020, 1, 1),
      );
      expect(hechaHaceMucho.overdueOn(_hoy), isNull);
    });

    test('inactiva no figura, aunque esté vencida o nunca hecha', () {
      final vencida = TaskSchedule(
        tipoFrecuencia: TipoFrecuencia.diaria,
        ultimaEjecucion: _ago(10),
        activo: false,
      );
      expect(vencida.overdueOn(_hoy), isNull);
      const nunca =
          TaskSchedule(tipoFrecuencia: TipoFrecuencia.diaria, activo: false);
      expect(nunca.overdueOn(_hoy), isNull);
    });

    test('hecha en el futuro (reloj adelantado) no está atrasada', () {
      final schedule = TaskSchedule(
        tipoFrecuencia: TipoFrecuencia.diaria,
        ultimaEjecucion: DateTime(2026, 12, 25),
      );
      expect(schedule.overdueOn(_hoy), isNull);
      expect(schedule.daysOverdueOn(_hoy), 0);
    });
  });

  group('[SCHEDULE] TaskSchedule.fromTareaPiscina', () {
    test('copia frecuencia, intervalo, última ejecución y activo', () {
      final tarea = TareaPiscina.fromJson({
        'tarea_id': 7,
        'piscina_id': 3,
        'obligatorio': true,
        'tipo_frecuencia': 'cada_x_dias',
        'intervalo': 3,
        'ultima_ejecucion': '2026-12-18T17:00:00+00:00',
        'activo': true,
      });
      final schedule = TaskSchedule.fromTareaPiscina(tarea);
      expect(schedule.tipoFrecuencia, TipoFrecuencia.cadaXDias);
      expect(schedule.intervalo, 3);
      expect(schedule.activo, isTrue);
      expect(schedule.overdueOn(_hoy), const TaskOverdue.days(1));
    });

    test('tarea sin frecuencia queda sin programar', () {
      final tarea = TareaPiscina(tareaId: 1, piscinaId: 1, obligatorio: false);
      expect(TaskSchedule.fromTareaPiscina(tarea).isScheduled, isFalse);
    });
  });

  group('[SCHEDULE] TaskOverdue', () {
    test('igualdad, nunca hecha y texto de depuración', () {
      expect(const TaskOverdue.days(2), const TaskOverdue.days(2));
      expect(const TaskOverdue.days(2), isNot(const TaskOverdue.days(3)));
      expect(const TaskOverdue.days(2), isNot(const TaskOverdue.never()));
      expect(const TaskOverdue.never().isNeverDone, isTrue);
      expect(const TaskOverdue.days(1).isNeverDone, isFalse);
      expect(const TaskOverdue.never().toString(), 'TaskOverdue.never()');
      expect(const TaskOverdue.days(4).toString(), 'TaskOverdue.days(4)');
    });
  });
}
