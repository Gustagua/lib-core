/// Diferencia de `America/Argentina/Buenos_Aires` con UTC: −3 h todo el año,
/// sin horario de verano. Por eso alcanza con un corrimiento fijo y no hace
/// falta una base de zonas horarias.
const Duration _argentinaUtcOffset = Duration(hours: -3);

/// Día de calendario en hora de Argentina del instante [instant].
///
/// El atraso de las tareas se cuenta con este día en el servidor, la web y la
/// app (Decisión de Cristian, 22/12/2026), sin importar en qué zona esté el
/// teléfono o el navegador: la última ejecución y «hoy» de `TaskSchedule` se
/// pasan con esta función, por ejemplo `argentinaDay(DateTime.now())`.
///
/// [instant] es un momento en el tiempo, en UTC o en la hora local del
/// dispositivo (da lo mismo). Lo que devuelve es una **fecha** (año, mes y
/// día, a las 00:00 como `TaskSchedule.dueDate`), no un instante: no se le
/// vuelve a aplicar esta función, porque correría el día según la zona del
/// dispositivo.
DateTime argentinaDay(DateTime instant) {
  final wallClock = instant.toUtc().add(_argentinaUtcOffset);
  return DateTime(wallClock.year, wallClock.month, wallClock.day);
}
