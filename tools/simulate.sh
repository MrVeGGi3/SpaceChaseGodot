#!/usr/bin/env bash
# Simulação de balanceamento: um bot joga a partida real em modo headless.
# Uso: tools/simulate.sh [dificuldades separadas por vírgula] [sementes] [dias máximos] [perfeito|medio]
#   ex.: tools/simulate.sh moderate,realistic 5 120
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-flatpak run org.godotengine.Godot}"
$GODOT --headless --path "Space Chase 2.0" --import >/dev/null 2>&1 || true
$GODOT --headless --path "Space Chase 2.0" -s res://tools/balance_runner.gd -- "${1:-}" "${2:-3}" "${3:-120}" "${4:-perfeito}" 2>&1 \
	| grep -vE 'OBJ: Ambient|resource_importer_obj|^\s*$|^Godot Engine|^WARNING|^\s+at: |GDScript backtrace|^\s+\[[0-9]+\]'
