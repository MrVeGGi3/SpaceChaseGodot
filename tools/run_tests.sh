#!/usr/bin/env bash
# Roda a suíte de testes do Space Chase em modo headless.
# Uso: tools/run_tests.sh [filtro]   (filtro = parte do nome do arquivo ou do teste)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-flatpak run org.godotengine.Godot}"
# Varredura do editor: registra class_name novos e reimporta o que mudou.
$GODOT --headless --path "Space Chase 2.0" --import >/dev/null 2>&1 || true
$GODOT --headless --path "Space Chase 2.0" -s res://tests/test_runner.gd -- "${1:-}" 2>&1 \
	| grep -vE 'OBJ: Ambient|resource_importer_obj|^\s*$|^Godot Engine'
exit "${PIPESTATUS[0]}"
