# Procedencia de las skills de este repo

Son skills `dart-*` y `flutter-*` que publica el equipo de Flutter en [flutter/agent-plugins](https://github.com/flutter/agent-plugins) (upstream de las `dart-*`: [dart-lang/skills](https://github.com/dart-lang/skills)). Doc: [docs.flutter.dev/ai/agent-skills](https://docs.flutter.dev/ai/agent-skills).

| Skill | Fuente oficial | Commit / versión al instalar | Licencia |
|---|---|---|---|
| `dart-add-unit-test` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-add-unit-test` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-collect-coverage` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-collect-coverage` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-fix-runtime-errors` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-fix-runtime-errors` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-generate-test-mocks` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-generate-test-mocks` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-migrate-to-checks-package` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-migrate-to-checks-package` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-resolve-package-conflicts` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-resolve-package-conflicts` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-run-static-analysis` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-run-static-analysis` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-use-doc-examples` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-use-doc-examples` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-use-path-package` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-use-path-package` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-use-pattern-matching` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-use-pattern-matching` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-use-primary-constructors` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-use-primary-constructors` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `dart-write-documentation` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/dart-write-documentation` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `flutter-implement-json-serialization` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/flutter-implement-json-serialization` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |
| `flutter-use-http-package` | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) · `skills/flutter-use-http-package` | `4525385` (2026-12-18), instalada el 2026-12-21 | BSD-3-Clause (The Flutter Authors) |

## Por qué estas y no otras

- Este repo es una librería Dart/Flutter sin UI (cliente Supabase, modelos, filtros, auth) que se consume por git con tag: se instalaron las guías de Dart (tests, mocks, cobertura, análisis estático, paquetes, estilo y documentación) y las dos de Flutter que aplican a una librería de datos (serialización JSON y paquete `http`).
- **No** se instalaron las skills de UI de Flutter (`flutter-add-widget-test`, `flutter-add-widget-preview`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-setup-localization`, `flutter-setup-declarative-routing`, `flutter-add-integration-test`, `flutter-apply-architecture-best-practices`): la librería no tiene vistas (ADR-001).
- **No** se instalaron `dart-use-ffigen`, `dart-setup-ffi-assets` ni `dart-build-cli-app`: el repo no usa FFI ni es una CLI.
- **No** se agregó el `.mcp.json` del repo fuente (`dart-mcp-server`): corre con el binario `dart` del **host** y este repo se desarrolla 100 % en Docker, sin Flutter en el host.
- Mismo origen y mismo criterio que `front-pileteria-pileteros-mobile` (instaladas con `e5558ea`, 2026-12-17); acá se instaló el HEAD vigente del 2026-12-21. `flutter-use-http-package` difiere de la copia del mobile por esa diferencia de commit.

## Cómo refrescarlas

```sh
git clone --depth 1 https://github.com/flutter/agent-plugins /tmp/agent-plugins
for s in $(ls .claude/skills | grep -E '^(dart|flutter)-'); do
  diff -rq /tmp/agent-plugins/skills/$s .claude/skills/$s --exclude=LICENSE
done
# con diffs: rm -rf .claude/skills/<s> && cp -r /tmp/agent-plugins/skills/<s> .claude/skills/<s> && cp /tmp/agent-plugins/LICENSE .claude/skills/<s>/
```
