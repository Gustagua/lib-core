#!/usr/bin/env bash
# Check del repo, DENTRO del contenedor: dependencias + análisis estático + tests.
#   docker compose -f compose.dev.yml run --rm flutter ./bin/check.sh
# Con la cola de la PC: docker-slot.sh lib-core -- docker compose -f compose.dev.yml run --rm flutter ./bin/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# Una sola versión de Flutter (.flutter-version): la imagen y el pubspec tienen que coincidir.
# (lib-core no tiene Codemagic; sí tiene el workflow de CI, que se valida abajo.)
V="$(tr -d '[:space:]' < .flutter-version)"
actual="$(flutter --version --machine | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')"
[ "$actual" = "$V" ] || { echo "Flutter $actual no coincide con .flutter-version ($V)"; exit 1; }
grep -q "^FROM ghcr.io/cirruslabs/flutter:$V\$" dockerfile.dev || { echo "dockerfile.dev no usa Flutter $V"; exit 1; }
grep -q "image: ghcr.io/cirruslabs/flutter:$V\$" .forgejo/workflows/ci.yml || { echo ".forgejo/workflows/ci.yml no usa Flutter $V"; exit 1; }
grep -qE "^  flutter: \">=$V <" pubspec.yaml || { echo "pubspec.yaml: environment.flutter no acorde a $V"; exit 1; }

# Release: la versión del pubspec tiene que tener su entrada en CHANGELOG.md (ver README, «Releases»).
P="$(sed -n 's/^version: *\([^ ]*\).*/\1/p' pubspec.yaml)"
grep -q "^## \[$P\]" CHANGELOG.md || { echo "CHANGELOG.md no tiene la entrada '## [$P]' de la versión del pubspec"; exit 1; }

flutter pub get

# Warnings e infos cortan el check (sin baseline; reglas en analysis_options.yaml).
flutter analyze --fatal-warnings --fatal-infos

flutter test

# El día de atraso es el de Argentina, no el de la máquina (lib-core#17): los tests de scheduling corren también con
# la máquina en otra zona (la corrida de arriba es en la del contenedor, UTC). Son zonas POSIX fijas: no piden tzdata.
for zone in '<+14>-14' '<-11>11'; do
  TZ="$zone" flutter test test/scheduling
done
