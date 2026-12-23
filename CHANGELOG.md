# Changelog

Formato [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado semántico
([semver](https://semver.org/lang/es/)). Antes de `1.0.0`, un cambio incompatible sube la
versión menor (`0.x.0`); desde `1.0.0`, la mayor. Cada versión publicada tiene su tag `vX.Y.Z`
(proceso en el README, «Releases»).

## [0.4.0] - pendiente de tag

### Agregado
- `argentinaDay(instante)`: día de calendario en hora de Argentina (UTC-3, sin horario de verano),
  sin depender de la zona del teléfono o del navegador. Con ese día se pasan a `TaskSchedule` la
  última ejecución y «hoy» (lib-core#17).

### Cambiado
- `TaskSchedule.fromTareaPiscina` toma el día de Argentina de `ultimaEjecucion`; antes contaba el
  día de la zona en la que venía el valor (lib-core#17). La regla de días no cambia.

## [0.3.0] - 2026-12-22

### Agregado
- Contrato del logger en Dart puro, sin Flutter, Sentry ni Hive: `LoggerPort` (`debug`/`info`/`warn`/`error`
  con `ctx`), `NullLogger` y `ConsoleLogger`. Las implementaciones concretas (`PersistentLogger`,
  `CrashReportingLogger`, Sentry) siguen en cada app (lib-core#13).

## [0.2.0] - 2026-12-22

Sin tag propio: sale en `v0.3.0`.

### Agregado
- `TaskSchedule` y `TaskOverdue`: única fuente Dart del vencimiento y el atraso de tareas por
  frecuencia, con los mismos casos que `backend-supabase` (lib-core#3).
- Check estricto: `flutter analyze --fatal-warnings --fatal-infos`, `flutter_lints` 6 y las reglas
  `unawaited_futures` y `use_build_context_synchronously` (lib-core#2).
- CI de PR en Forgejo Actions (`.forgejo/workflows/ci.yml`, check `ci / check (pull_request)`), que corre `bin/check.sh`.
- Docker de desarrollo (`dockerfile.dev`, `compose.dev.yml`) y `bin/check.sh`, que también valida
  que la versión del `pubspec.yaml` tenga su entrada en este archivo.

### Cambiado
- Flutter fijado en 3.35.7 (`.flutter-version`).
- `supabase_flutter` acotado a `^2.13.0` (`>=2.13.0 <3.0.0`; antes `^2.0.0`). `Supabase.initialize`
  usa `publishableKey`.

### Eliminado (incompatible)
- `EnvironmentConfig.serviceRoleKey`: una lib que se compila dentro de apps
  cliente no debe traer una clave `service_role`, ni siquiera la demo local (D-16). Quien la
  necesite en desarrollo local la toma de `supabase status` o de un `--dart-define`.

## [0.0.1]

- Versión inicial migrada desde el monorepo (`packages/core`).
