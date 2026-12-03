---
tags: [arquitetura, save]
codigo: res://autoload/save_system.gd
---

# Sistema de Save (estado atual)

> [!info] Substituído na Fase 2
> Esta nota descreve o save **antigo** (formato v0). O atual é o `SaveSystem` de [[ADR-002 Save versionado em user]]; saves v0 em `user://saves/` são migrados ao ler.

## Onde
3 slots em `res://Data/slot_1.json`, `slot_2.json`, `slot_3.json`.

> [!danger] `res://` não é gravável em build exportado
> Funciona no editor, mas no executável (e na Web) a escrita falha. Deve ser `user://`. Os arquivos de slot também estão **commitados** no repositório.

## Quem usa
- Menu → `save_screen.gd` mostra preview dos slots (`_showSlot`).
- Jogo → `GameSaveLoadScreen.gd` tem 3 nós `SaveManager` (um `DataManipulator` por slot) e chama `_save(i)` / `_load(i)` após um `await` de 5 s "fake".
- `MainLevel._ready()` chama `_load(slot_index)` quando é "Continuar".

## Schema JSON atual

```jsonc
{
  "player":      { "position": {x,y}, "thirsty", "hungry", "sleepy", "crazyness", "oxygen_tank", "outside", "speed" },
  "resources":   { "oxygen", "hidrogen", "energy", "fuel", "metal", "water", "organics" },
  "gametype":    { "type" },                         // sempre null
  "gametime":    { "day", "month", "hour", "minutes" },
  "time_var":    { "t_day", "t_month", "t_year", "t_hour", "t_minutes" },  // data real do save
  "cons_misc":   { "has_syntetizor", "construction_boost", "has_water_condenser",
                   "fix_robots_number", "hidroponics_number", "miner_number", "solar_panel_number" },
  "studies_misc":{ "metal_bonus", "electronic_bonus", "organics_bonus" },
  "fix_robot_status":   { "positions":[[x,y]], "time_constructed":[], "time_to_fix":[], "time_to_manutence":[],
                          "is_constructed":[], "is_in_construction":[], "is_broken":[] },
  "hidroponics_status": { ...mesmos arrays..., "organics_earnt":[] },
  "miner_robot_status": { ...mesmos arrays..., "iron_earnt":[] },
  "solar_panel_status": { ...mesmos arrays... },
  "syntetizor_stats":   { "position":{x,y}, "time_constructed", ... },   // objeto único
  "water_condenser":    { "position":{x,y}, ..., "water_earnt" },         // objeto único
  "botanics_studies" / "electronics_studies" / "mechanics_studies":
                        { "actual_level", "actual_experience", "level_experience_to_upgrade", "current_time_focus" }
}
```

Estrutura em "arrays paralelos" (um array por campo) — frágil e verbosa. Cada tipo de construção tem ~10 linhas de save e ~12 de load copiadas.

## Bugs do save (resumo)
| # | Problema |
|---|---|
| S1 | Arrays de construção **não são limpos** entre saves → o segundo save na mesma sessão duplica tudo |
| S2 | `load_studies_stats()` nunca é chamado; carrega Eletrônica 2× e Mecânica nunca |
| S3 | Robô de conserto: `time_constructed = bool(...)` |
| S4 | Hidropônica: `is_constructed = float(...)`, `water_earnt = bool(...)` (campo nem existe; deveria ser `organics_earnt`) |
| S5 | Condensador: salva `is_broken` com o valor de `is_in_construction`; `water_earnt` carregado como `bool`; `is_constructed` como `float` |
| S6 | Sintetizador e condensador: `time_constructed = float(is_constructed)` |
| S7 | `fuel` é salvo mas não carregado |
| S8 | `boost_construction` e `fix_robots` são salvos, mas recalculados todo frame |
| S9 | Valores aleatórios (taxa do minerador, bônus de estudo) não são salvos |
| S10 | Sem versão de schema, sem tratamento de arquivo ausente/corrompido (`FileAccess.open` nulo → crash) |
| S11 | Grupo do sintetizador: o save busca `"Syntetizor"`; a cena tem `"Sintetyzor"` **e** `"Syntetizor"` — funciona, mas é um dos 3 nomes diferentes para a mesma coisa |

## Proposta
Cada entidade implementa `to_dict()` / `from_dict()`; o `SaveSystem` só agrega. Ver [[ADR-002 Save versionado em user]] e [[Arquitetura Alvo]].
