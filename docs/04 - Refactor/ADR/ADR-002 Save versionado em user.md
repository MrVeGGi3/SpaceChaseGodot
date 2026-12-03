---
tags: [adr, refactor, save]
status: aceita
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
  "victory": { "nozzle_metal": 40, "reactor_metal": 0, "fuel_h2": 0 },
  "events": { "active": { "sandstorm": 380 }, "elapsed_minutes": 4320 },
  "stats": { "events_faced": 3, "constructions_built": 12 }
}
```
> `stats` (Fase 3.6) segue a mesma regra. Os finais vistos ficam fora dos slots, em `user://endings.cfg` (`ConfigFile`, seção `endings`). `events` entrou na Fase 3.2 (imprevistos ativos e minutos restantes). Campo novo e opcional: saves sem ele carregam sem eventos, sem subir a versão.
4. Cada entidade implementa `to_dict()` / `from_dict()`. `SaveSystem` só agrega.
5. `migrate(data)` sobe versões antigas para a atual.
6. Arquivo ausente/corrompido → slot "vazio" sem crash.

## Implementação (2026-12-03)
`autoload/save_system.gd` (`SaveSystem`): `save(slot)`, `load_slot(slot)`, `read(slot)`, `migrate(data)`.
- Partes fixas: `TimeManager`, `ResourceStore`, `GameManager.victory_*`, `ConstructionSystem.to_array/load_array`.
- Partes da cena entram no grupo `persist` com `persist_key()` (`"player"`, `"studies.botany"`…), `to_dict()` e `from_dict()`.
- Construções são recriadas dentro do nó do grupo `world` (o `MainLevel`).
- `migrate` sobe o formato da Fase 1 (v0, sem `version`) para v1.
- `Data/save.gd` virou `SaveSlotView`, só a prévia do slot (agora com a data **de jogo** correta).
- Diferenças do esboço acima: estudos guardam `bonus` (valor sorteado único), não `rolled_bonus`; o XP do próximo nível é derivado do nível.

## Alternativas
- **`ResourceSaver` com `.tres`** — trivial de implementar, mas permite execução de código ao carregar arquivos de terceiros e acopla o save às classes.
- **Binário (`store_var`)** — compacto, mas difícil de depurar.

## Consequências
- ✅ Funciona em PC e Web (IndexedDB).
- ✅ Adicionar uma construção não mexe no SaveSystem.
- ⚠️ Saves atuais (`res://Data/slot_*.json`) não serão migrados — aceitável, o jogo não foi publicado.
