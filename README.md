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

`bin/check.sh` reproduce el estado actual como línea base: 1 aviso `info` de análisis y 4 tests preexistentes que fallan (esperan `idreporte`, el código devuelve `id`) están excluidos y anotados dentro del script; arreglarlos es trabajo aparte. Con `-p <nombre>` propio se aíslan los contenedores. Skills de dominio y su procedencia: `.claude/skills/PROCEDENCIA.md`.

## Licencia

Uso propio — todos los derechos reservados. Ver [LICENSE](./LICENSE).
