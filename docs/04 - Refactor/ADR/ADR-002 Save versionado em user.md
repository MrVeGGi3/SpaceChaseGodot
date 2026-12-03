---
tags: [adr, refactor, save]
status: proposta
data: 2026-12-02
---

# ADR-002 — Save versionado em `user://`

## Contexto
O save atual escreve em `res://Data/` (somente leitura em builds), usa arrays paralelos por campo, não tem versão e tem vários bugs de tipo e duplicação ([[Sistema de Save]]).

## Decisão
1. Arquivos em `user://saves/slot_<n>.json`.
2. Escrita atômica: grava em `slot_<n>.json.tmp` e renomeia.
3. Schema com versão:
```json
{
  "version": 1,
  "meta": { "saved_at": "2026-12-02T20:00:00", "difficulty": "moderate", "game_time": "D3 14:20" },
  "time": { ... },
  "resources": { "oxygen": 5000, ... },
  "player": { "position": [x, y], "vitals": { ... }, "outside": true },
  "constructions": [
    { "type": "hydroponics", "position": [x, y], "state": "ACTIVE", "progress": 60, "maintenance_timer": 120, "stored": 3.2 }
  ],
  "studies": { "metallurgy": { "level": 2, "xp": 300, "rolled_bonus": [3, 6] }, ... },
  "victory": { "nozzle_metal": 40, "reactor_metal": 0, "fuel_h2": 0 }
}
```
4. Cada entidade implementa `to_dict()` / `from_dict()`. `SaveSystem` só agrega.
5. `migrate(data)` sobe versões antigas para a atual.
6. Arquivo ausente/corrompido → slot "vazio" sem crash.

## Alternativas
- **`ResourceSaver` com `.tres`** — trivial de implementar, mas permite execução de código ao carregar arquivos de terceiros e acopla o save às classes.
- **Binário (`store_var`)** — compacto, mas difícil de depurar.

## Consequências
- ✅ Funciona em PC e Web (IndexedDB).
- ✅ Adicionar uma construção não mexe no SaveSystem.
- ⚠️ Saves atuais (`res://Data/slot_*.json`) não serão migrados — aceitável, o jogo não foi publicado.
