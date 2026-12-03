---
tags: [design, gdd, recursos]
codigo: res://autoload/resource_store.gd, res://data/balance/game_start.tres
---

# Recursos

Seis recursos no GDD (+ combustível, que aparece só no código). Todos vivem em `GameManager` (autoload).

| Recurso | Unidade | Variável | Fonte (GDD) | Valor inicial (novo jogo) | Consumido por |
|---|---|---|---|---|---|
| Oxigênio | L | `oxigen` | [[Sintetizador]] | 5000 | Respirar dentro da nave |
| Hidrogênio | L | `hidrogen` | [[Sintetizador]] | 300 | Sintetizador; combustível (vitória) |
| Energia | A/h | `energy` | Painel Solar, Sintetizador | 20 | Sintetizador; Condensador (0,1 A/h por hora); nave à noite (0,05/min); dormir (0,01/min) |
| Orgânicos | kg | `organics` | Hidropônica | 200 | Comer |
| Metal | kg | `metal` | Robô de Mineração | 500 | Construir; consertar a nave (vitória) |
| Água | L | `water` | Condensador de Água, Sintetizador | 2800 | Beber; Sintetizador |
| Combustível | L | `fuel` | ❌ nenhuma | 0 | Vitória (≥ 2000 L no código) |

Valores iniciais definidos em `main_level.gd` → `_set_resources_value(2800, 5000, 300, 20, 500, 200)`.

> [!bug] Combustível não tem fonte
> `GameManager.fuel` existe, é salvo, e a vitória exige `fuel >= 2000`, mas nada produz combustível. No GDD a condição é **5000 L de H₂**. Proposta: eliminar `fuel` e usar `hidrogen` diretamente. Ver [[Divergências GDD x Código]].

> [!bug] Recursos podem ficar negativos
> `_set_resources_to_zero()` itera sobre uma cópia dos valores e não altera nada. Ver [[Bugs Conhecidos#B10]].

## Exibição
HUD (`StatusControl.gd`) mostra os recursos como inteiros com unidade (`"%d L"`, `"%d A/h"`, `"%d Kg"`).

Relacionado: [[Construções]], [[Tabela de Balanceamento]].
