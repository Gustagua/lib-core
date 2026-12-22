# lib-core

Librería Dart compartida: cliente Supabase, configuración de entorno y modelos de datos comunes

**Estado: migrado desde el monorepo `gustagua`** — repo creado según la nomenclatura de [ADR-001](https://github.com/Gustagua/docs-organizacion/blob/main/docs/decisiones/ADR-001-multi-repo-capa-usuario-plataforma.md); el código y su historial vienen del monorepo original.

## Contexto

Parte del sistema [Gustagua](https://github.com/Gustagua). La arquitectura, los flujos y las decisiones viven en la [documentación de la organización](https://github.com/Gustagua/docs-organizacion).

- Antes: `packages/core`. Lo usan todos los `front-*` por dependencia git con tag `vX.Y.Z`, sin publicarse en pub.dev.
- Stack: Dart/Flutter (paquete `gustagua_core`).

## Sin lógica de pantalla ni secretos

Esta librería es lo único que conoce el cliente Supabase del lado de las apps: **no contiene lógica de UI** y la configuración sale de `--dart-define`, **nunca de claves en el código**. Las claves por defecto que trae son las del Supabase local de desarrollo. Un cambio incompatible exige subir la versión mayor y un tag nuevo: las apps fijan el tag.

## Desarrollo (Docker)

Todo corre en Docker; no hace falta Flutter en el host. La imagen (`lib-core-dev:latest`) usa la misma versión de Flutter que las apps: **3.35.7**, una sola para todo. La fuente es `.flutter-version`, y la misma versión va en `dockerfile.dev` y en `environment.flutter` de `pubspec.yaml`; `bin/check.sh` falla si dejan de coincidir. Al subir de versión se cambian los tres a la vez (la decide el agente de decisiones, §2).

```sh
docker compose -f compose.dev.yml build            # solo cuando cambia dockerfile.dev
docker compose -f compose.dev.yml run --rm flutter ./bin/check.sh   # pub get + análisis + tests
```

`bin/check.sh` verifica la versión de Flutter, resuelve dependencias, corre `flutter analyze --fatal-warnings --fatal-infos` (reglas estrictas en `analysis_options.yaml`: `unawaited_futures`, `use_build_context_synchronously`, `avoid_print`, `prefer_const_constructors`, `always_declare_return_types`; `flutter_lints` 6) y todos los tests, sin exclusiones. No hay baseline: el análisis está limpio, así que cualquier warning o info nuevo corta el check. Con `-p <nombre>` propio se aíslan los contenedores. Skills de dominio y su procedencia: `.claude/skills/PROCEDENCIA.md`.

## Releases

Las apps consumen `lib-core` por git con tag (`ref: vX.Y.Z`), así que cada versión que llega a una app es un tag. Semver: antes de `1.0.0`, un cambio incompatible sube la menor (`0.x.0`) y uno compatible, el parche; desde `1.0.0`, la mayor.

1. En el PR del cambio, agregá la entrada en `CHANGELOG.md` (`## [X.Y.Z]`, con Agregado / Cambiado / Eliminado) y subí `version` en `pubspec.yaml`. `bin/check.sh` falla si la versión del pubspec no tiene su entrada.
2. Mergeá a `develop` (el check de CI tiene que estar verde).
3. Con `develop` ya mergeado, en el commit del merge: `git tag vX.Y.Z <sha>` y `git push origin vX.Y.Z`. El tag solo se crea cuando un issue lo pide (no se hace en cada PR); al tagear, el título de la entrada del changelog pasa de «pendiente de tag» a la fecha.
4. Subí el `ref` en las apps y en `lib-ui`, en cascada: `lib-core` → `lib-ui` → apps. Un cambio acá no llega a una app hasta que se actualiza su `ref`.

Hoy el espejo a GitHub no autentica y los `pubspec.yaml` de las apps apuntan a `github.com`: el tag de Forgejo no llega a las apps hasta resolver eso (decisión de Cristian, ver la documentación de la organización).

## Licencia

Uso propio — todos los derechos reservados. Ver [LICENSE](./LICENSE).
