---
tags: [adr, refactor]
status: proposta
data: 2026-12-02
---

# ADR-001 — Dados de balanceamento em Resources

## Contexto
Custos, tempos, taxas e bônus estão espalhados em chamadas posicionais (`set_initial_status(7200, 100, 20000, 500)`), constantes por script, arrays em `studies.gd` e `@export`s sobrescritos no `_ready`. Mudar um número exige achar o script certo; o GDD e o código divergem em vários pontos ([[Divergências GDD x Código]]).

## Decisão
Todo número de balanceamento vive em `Resource`s customizados (`.tres`) em `res://data/`: `ConstructionData`, `ProductionData`, `StudyData`, `SynthesisRecipe`, `VitalsConfig`, `DifficultyProfile`, `StartResources`.

## Alternativas
- **JSON/CSV** — editável fora do Godot, mas sem tipagem, sem preview no inspector, sem referência direta a cenas/texturas.
- **Constantes em um autoload** — simples, mas mistura tudo num arquivo e não permite variações (dificuldade) sem `if`.

## Consequências
- ✅ Balanceamento editável no inspector; [[Tabela de Balanceamento]] vira espelho dos `.tres`.
- ✅ Dificuldade = trocar o `DifficultyProfile`.
- ✅ Uma cena genérica de construção.
- ⚠️ `.tres` compartilhados: nunca modificar em runtime (use `duplicate()` se precisar de estado).
