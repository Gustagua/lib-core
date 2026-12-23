// test/scheduling/argentina_day_test.dart
//
// El atraso de las tareas se cuenta con el día de Argentina (Decisión de Cristian,
// 22/12/2026, lib-core#17). `bin/check.sh` corre esta carpeta con la máquina en UTC
// y en otras dos zonas: todo lo de acá tiene que dar lo mismo en las tres.
//
// La tabla `_shared` son los casos COMPARTIDOS con backend-supabase
// (supabase/tests/9l_tarea_vencida.sql, `pileteria.tarea_vencida`; backend-supabase#100):
// mismos instantes, con su desfase de Argentina, y mismos resultados. Del lado SQL,
// «hoy» es `(instante AT TIME ZONE 'America/Argentina/Buenos_Aires')::date`. Si se
// cambia un caso, se cambia en las dos.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

/// Un caso compartido: cuándo se hizo, desde qué instante se mira y el atraso
/// esperado en días (`null` = no figura entre las atrasadas).
class _Shared {
  const _Shared(
    this.description,
    this.tipo,
    this.done,
    this.now,
    this.expectedDays,
  );

  final String description;
  final TipoFrecuencia tipo;
  final String done;
  final String now;
  final int? expectedDays;
}

const _shared = <_Shared>[
  // ---- la hora de la ejecución: a las 21:00 ya es el día siguiente en UTC
  _Shared(
    'diaria hecha el 20/12 a las 20:59: el 22/12 lleva 1 día',
    TipoFrecuencia.diaria,
    '2026-12-20T20:59:00-03:00',
    '2026-12-22T12:00:00-03:00',
    1,
  ),
  _Shared(
    'diaria hecha el 20/12 a las 21:00: el 22/12 lleva 1 día',
    TipoFrecuencia.diaria,
    '2026-12-20T21:00:00-03:00',
    '2026-12-22T12:00:00-03:00',
    1,
  ),
  _Shared(
    'diaria hecha el 20/12 a las 23:59: el 22/12 lleva 1 día',
    TipoFrecuencia.diaria,
    '2026-12-20T23:59:00-03:00',
    '2026-12-22T12:00:00-03:00',
    1,
  ),
  // ---- la hora de «hoy»: hasta las 23:59 de Argentina sigue siendo el mismo día
  _Shared(
    'mirada el 21/12 a las 20:59: vence hoy, no figura',
    TipoFrecuencia.diaria,
    '2026-12-20T12:00:00-03:00',
    '2026-12-21T20:59:00-03:00',
    null,
  ),
  _Shared(
    'mirada el 21/12 a las 21:00: vence hoy, no figura',
    TipoFrecuencia.diaria,
    '2026-12-20T12:00:00-03:00',
    '2026-12-21T21:00:00-03:00',
    null,
  ),
  _Shared(
    'mirada el 21/12 a las 23:59: vence hoy, no figura',
    TipoFrecuencia.diaria,
    '2026-12-20T12:00:00-03:00',
    '2026-12-21T23:59:00-03:00',
    null,
  ),
  _Shared(
    'mirada el 22/12 a las 00:00: 1 día de atraso',
    TipoFrecuencia.diaria,
    '2026-12-20T12:00:00-03:00',
    '2026-12-22T00:00:00-03:00',
    1,
  ),
  // ---- cambio de mes
  _Shared(
    'mensual hecha el 30/11 a las 23:00: el 31/12 lleva 1 día',
    TipoFrecuencia.mensual,
    '2026-11-30T23:00:00-03:00',
    '2026-12-31T12:00:00-03:00',
    1,
  ),
  _Shared(
    'diaria hecha el 29/11: el 30/11 a las 22:00 vence hoy, no figura',
    TipoFrecuencia.diaria,
    '2026-11-29T12:00:00-03:00',
    '2026-11-30T22:00:00-03:00',
    null,
  ),
  // ---- cambio de año
  _Shared(
    'diaria hecha el 31/12 a las 22:00: el 2/1 lleva 1 día',
    TipoFrecuencia.diaria,
    '2026-12-31T22:00:00-03:00',
    '2027-01-02T12:00:00-03:00',
    1,
  ),
  _Shared(
    'diaria hecha el 30/12: el 31/12 a las 21:30 vence hoy, no figura',
    TipoFrecuencia.diaria,
    '2026-12-30T12:00:00-03:00',
    '2026-12-31T21:30:00-03:00',
    null,
  ),
  _Shared(
    'mensual hecha el 31/12 a las 21:00: el 1/2 lleva 1 día',
    TipoFrecuencia.mensual,
    '2026-12-31T21:00:00-03:00',
    '2027-02-01T12:00:00-03:00',
    1,
  ),
];

void main() {
  group('[SCHEDULE] argentinaDay', () {
    test('el día cambia a las 03:00 UTC, que son las 00:00 de Argentina', () {
      expect(
        argentinaDay(DateTime.utc(2026, 12, 21, 2, 59, 59, 999)),
        DateTime(2026, 12, 20),
      );
      expect(
        argentinaDay(DateTime.utc(2026, 12, 21, 3)),
        DateTime(2026, 12, 21),
      );
    });

    test(
      'el mismo instante da lo mismo en UTC, con desfase o en hora local',
      () {
        final utc = DateTime.utc(2026, 12, 21, 0, 30);
        final argentina = DateTime.parse('2026-12-20T21:30:00-03:00');
        final tokyo = DateTime.parse('2026-12-21T09:30:00+09:00');
        for (final instant in [utc, argentina, tokyo, utc.toLocal()]) {
          expect(argentinaDay(instant), DateTime(2026, 12, 20));
        }
      },
    );

    test('devuelve una fecha sin hora, como TaskSchedule.dueDate', () {
      final day = argentinaDay(DateTime.utc(2026, 7, 9, 15, 45, 30));
      expect(day, DateTime(2026, 7, 9));
      expect(day.isUtc, isFalse);
    });

    test('cambio de mes, de año y 29 de febrero', () {
      expect(
        argentinaDay(DateTime.utc(2026, 12, 1, 2)),
        DateTime(2026, 11, 30),
      );
      expect(argentinaDay(DateTime.utc(2027, 1, 1, 2)), DateTime(2026, 12, 31));
      expect(argentinaDay(DateTime.utc(2024, 3, 1, 2)), DateTime(2024, 2, 29));
    });

    test('sin horario de verano: en julio y en enero es UTC-3', () {
      expect(argentinaDay(DateTime.utc(2027, 1, 15, 3)), DateTime(2027, 1, 15));
      expect(
        argentinaDay(DateTime.utc(2027, 1, 15, 2, 59)),
        DateTime(2027, 1, 14),
      );
      expect(argentinaDay(DateTime.utc(2027, 7, 15, 3)), DateTime(2027, 7, 15));
      expect(
        argentinaDay(DateTime.utc(2027, 7, 15, 2, 59)),
        DateTime(2027, 7, 14),
      );
    });
  });

  group('[SCHEDULE] casos compartidos con backend-supabase', () {
    for (final c in _shared) {
      final done = DateTime.parse(c.done);
      final today = argentinaDay(DateTime.parse(c.now));
      final expected = c.expectedDays == null
          ? null
          : TaskOverdue.days(c.expectedDays!);

      test(c.description, () {
        final schedule = TaskSchedule(
          tipoFrecuencia: c.tipo,
          ultimaEjecucion: argentinaDay(done),
        );
        expect(schedule.overdueOn(today), expected);
      });

      test('${c.description} (fromTareaPiscina)', () {
        final tarea = TareaPiscina(
          tareaId: 1,
          piscinaId: 1,
          obligatorio: true,
          tipoFrecuencia: c.tipo,
          ultimaEjecucion: done,
        );
        expect(TaskSchedule.fromTareaPiscina(tarea).overdueOn(today), expected);
      });
    }

    test('nunca hecha: atrasada sin días, sin fecha que convertir', () {
      final tarea = TareaPiscina(
        tareaId: 1,
        piscinaId: 1,
        obligatorio: true,
        tipoFrecuencia: TipoFrecuencia.diaria,
      );
      final schedule = TaskSchedule.fromTareaPiscina(tarea);
      expect(schedule.ultimaEjecucion, isNull);
      expect(
        schedule.overdueOn(argentinaDay(DateTime.utc(2026, 12, 22))),
        const TaskOverdue.never(),
      );
    });
  });
}
