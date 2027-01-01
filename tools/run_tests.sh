#!/usr/bin/env bash
# Roda a suíte de testes do Space Chase em modo headless.
# Uso: tools/run_tests.sh [filtro]   (filtro = parte do nome do arquivo ou do teste)
# Sem filtro, divide os arquivos entre 3 processos.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-flatpak run org.godotengine.Godot}"
# Varredura do editor: registra class_name novos e reimporta o que mudou.
$GODOT --headless --path "Space Chase 2.0" --import >/dev/null 2>&1 || true
run() {
	$GODOT --headless --path "Space Chase 2.0" -s res://tests/test_runner.gd -- "$@" 2>&1 \
		| grep -vE 'OBJ: Ambient|resource_importer_obj|^\s*$|^Godot Engine'
	return "${PIPESTATUS[0]}"
}
if [ -n "${1:-}" ]; then
	run "$1"
	exit
fi
PARTS=3
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
pids=()
for ((i = 0; i < PARTS; i++)); do
	run "" "$i" "$PARTS" >"$OUT/$i" &
	pids+=($!)
done
status=0
for pid in "${pids[@]}"; do wait "$pid" || status=1; done
cat "$OUT"/*
# Uma parte que caiu no meio não imprime o resumo: isso também é falha.
done_parts=$(grep -hcE '^[0-9]+ testes, ' "$OUT"/* | awk '{s += $1} END {print s}')
if [ "$done_parts" -ne "$PARTS" ]; then
	echo "FALHA: só $done_parts de $PARTS partes terminaram"
	status=1
fi
grep -hE '^[0-9]+ testes, ' "$OUT"/* | awk '{t += $1; f += $3} END {print "TOTAL: " t " testes, " f " falhas"}'
exit $status
