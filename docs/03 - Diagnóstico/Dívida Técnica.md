---
tags: [diagnostico, divida-tecnica]
---

# Dívida Técnica

Problemas que não são bugs visíveis, mas tornam o código difícil de mudar.

## Polling em `_process`
Quase tudo roda todo frame:
- `tr("KEY")` em ~20 scripts (ver [[Localização]]).
- HUD reescreve todos os labels e barras.
- `GameManager.check_available_fix_robots()` varre o grupo `FixRobot`.
- `time_cons_audio_set.gd` busca o grupo `Construction`.
- `Sintetizor` mostra/esconde a si mesmo conforme uma flag.
- `SpawnButton` reescreve texto dos botões.

**Direção:** sinais (`resource_changed`, `status_changed`, `construction_state_changed`) e atualização só na mudança.

## God object (`GameManager`)
Mistura estado da partida, regras, flags de UI e strings de status. Qualquer script lê e escreve qualquer campo.
**Direção:** separar em serviços com API pequena — ver [[Arquitetura Alvo]].

## Estado por booleanos
Construções usam `is_in_construction`, `is_constructed`, `is_broken`, `is_being_fixed` + `actual_button_mode` (string). Combinações inválidas são possíveis (ex.: `is_constructed` e `is_in_construction` ao mesmo tempo após load).
**Direção:** `enum State { PLACING, PENDING, BUILDING, ACTIVE, BROKEN, REPAIRING }`.

## Duplicação
- O `_process` das 5 subclasses de `Construction` é praticamente idêntico.
- As 3 subclasses de `StudiesUI` também.
- 7 scripts de `ProgressBar` quase iguais.
- `save.gd`: ~10 linhas copiadas por tipo de construção, para save e para load.
- `save_screen.gd` e `GameSaveLoadScreen.gd` duplicam lógica de slots.
- 3 instâncias de `DataManipulator` (uma por slot) quando bastaria uma.

**Direção:** dados em `Resource` ([[ADR-001 Dados de balanceamento em Resources]]); uma cena genérica de construção parametrizada.

## Atribuição a cópias
Padrão repetido: `for value in [a, b, c]: value = 0` — não altera nada. Aparece em `player.gd`, `GameManager.gd`, `Sintetizor.gd`. Também `@onready var lista = [x, y]` congela os valores do momento do `_ready`.

## Números mágicos
Balanceamento espalhado em chamadas posicionais: `set_initial_status(7200, 100, 20000, 500)`, `_set_resources_value(2800, 5000, 300, 20, 500, 200)`, constantes em cada script, e `@export`s sobrescritos por código no `_ready` (o valor do inspector é ignorado).
**Direção:** [[Tabela de Balanceamento]] → Resources `.tres`.

## Acoplamento por caminho
`$"../Cockpit"`, `$"../RadarConditionsList"`, `get_first_node_in_group("player")` (e `"Player"`), `ImportantNodesStorage` injetando nós num autoload. Reorganizar a árvore quebra tudo.
**Direção:** `@export` de dependências, ou sinais para cima / chamadas para baixo.

## `Engine.time_scale` como relógio do jogo
Acelera também UI, áudio e física. Ver [[Tempo e Ciclo Dia-Noite]].

## Nomes inconsistentes
| Conceito | Variações encontradas |
|---|---|
| Oxigênio | `oxigen`, `oxygen`, `oxigen_tank`, `O2` |
| Hidrogênio | `hidrogen`, `H2` |
| Sintetizador | `Sintetizor`, `Sintetyzor`, `Syntetizor`, `Sintetizator`, `SintetyzeInterfacer` |
| Hidropônica | `Hidroponics`, `Hidroponic`, `hidro` |
| Manutenção | `manutence` |
| Robô de conserto | `FixRobot`, `ConstructRobot`, `ConstructionRobot`, `ConsertRobot`, `cons_robot` |
| Mecânica/Metalurgia | `Mechanics`, `Mechnics`, `Metalurgic`, `Metal` |
| Pasta | `characther` |
| Outros | `crazyness`, `instancied`, `acess`, `earnt`, `Hidroponics_buikd` |

Português e inglês misturados em identificadores, comentários e `print`. Ver [[Convenções de Código]] e [[ADR-003 Identificadores em inglês]].

## Prints de debug
`print("Botão Play Apertado")`, `print("Estou pressionando a tecla de Fullscreen")`, etc. espalhados.

## Loading falso
`LoadingScreen` e os `await create_timer(5.0)` do save não carregam nada — só esperam. Usar `ResourceLoader.load_threaded_request` se for necessário.

## Higiene do repositório
- `space-chase-2.0-(4.4)/` — cópia inteira da versão Godot 4.4, **versionada** (477 arquivos). O histórico do git já guarda isso; remover.
- `Assets/sprites/Novo(a) Arquivo do WinRAR.rar` — arquivo compactado no projeto (nas duas pastas).
- `Assets/images/constructions/Robô de Conserto.png~` — backup de editor.
- `Data/slot_*.json` — saves de teste versionados.
- `scenes/menu/Mars I.jpeg` — imagem dentro de pasta de cenas.
- `Assets/models/loading/rover_rotation.gd` — script dentro de Assets.
- Nomes com acento corrompido: `BaseBotÃ£o.png`.
- Espaços e acentos em caminhos (`Space Chase 2.0/`, `Condensador de Água.png`) — funcionam, mas complicam CLI/CI e exportação Web.
- ~161 MB em `Assets/` (vídeo `mars.mp4`, `.fbx`, `.glb`, `.obj`) — Git LFS avaliado: não usar por enquanto; vídeos sem uso apagados (2026-12-03).
- `.gitignore` só ignora `.godot/`.
- Sem testes automatizados.
