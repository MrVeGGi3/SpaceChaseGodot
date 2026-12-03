---
tags: [arquitetura, estado-atual]
---

# Visão Geral da Arquitetura (antes do refactor)

> [!warning] Retrato histórico
> Esta nota descreve o código **antes** da Fase 2. A estrutura atual está em [[Mapa de Scripts]] e [[Arquitetura Alvo]]; os caminhos citados aqui (`scripts/`, `scenes/`, `Data/`) não existem mais.

> [!info] Escopo
> Descreve o código como está no commit `d5c822e`. O projeto ativo é `Space Chase 2.0/` (Godot 4.5 na época; migrado para 4.7 depois). A pasta `space-chase-2.0-(4.4)/` era uma **cópia antiga versionada** (477 arquivos, removida na Fase 0) — ver [[Dívida Técnica#Higiene do repositório]].

## Números
- ~3.300 linhas de GDScript em 60 scripts.
- Maior script: `Data/save.gd` (566 linhas).
- `Assets/` ocupa ~161 MB (inclui vídeo `.mp4`, modelos 3D `.glb/.fbx/.obj`).

## Autoloads (singletons)

| Nome | Script | Papel real |
|---|---|---|
| `GameManager` | `scripts/Global/GameManager.gd` | Estado global: recursos, relógio, contagem de construções, bônus de estudos, flags de UI, slot de save, condições de vitória |
| `InstantiateConstructionsManager` | `scripts/Global/InstantiateConstructionsManager.gd` | Instancia e posiciona construções com o mouse; guarda preloads das 6 cenas |

`GameManager` é um *god object*: mistura dados de partida, estado de UI (`can_activate_sint_ui`, `is_paused`) e regras (boost). Ver [[Dívida Técnica]].

## Árvore do MainLevel (resumo)

```
MainLevel (Node2D)            main_level.gd — relógio, perda de status, morte
├── Player                    player.gd — movimento por clique, status
├── SpaceShuttle              SpaceShuttle.gd — porta de entrada da nave
├── InsideSpaceShuttle        inside_space_shuttle.gd — ações de recuperação
├── StatusControl             StatusControl.gd — HUD + controle de tempo
├── Cockpit                   cockpit.gd
├── RadarConditionsList       radar_conditions_list.gd + check_box_win_condition.gd
├── Constructions             constructionsUI.gd + SpawnButton.gd
├── ImportantNodesStorage     injeta referências no autoload de construções
├── SintetyzerInterface       Sintetizor.gd
├── Studies                   StudiesInterface.gd
├── Botanics/Mechanics/ElectronicInterface   studies/*
├── SaveLoadScreen            GameSaveLoadScreen.gd (+ 3× SaveManager = save.gd)
├── PauseMenu                 pause_menu.gd
└── [construções instanciadas em runtime como filhas diretas]
```

## Padrões de comunicação usados hoje

```mermaid
flowchart TD
    subgraph Autoloads
      GM[GameManager]
      ICM[InstantiateConstructionsManager]
    end
    ML[main_level.gd] -- escreve relógio/status --> GM
    ML -- escreve status --> P[Player]
    HUD[StatusControl] -- lê todo frame --> GM
    HUD -- lê todo frame --> P
    C[Construções] -- lê boost / escreve recursos --> GM
    GM -- get_nodes_in_group FixRobot todo frame --> C
    SB[SpawnButton] --> ICM
    INS[ImportantNodesStorage] -- injeta nós --> ICM
    ICM -- add_child --> ML
    SINTV[SintetyzorCons] -- flag can_activate_sint_ui --> GM
    SINTUI[Sintetizor UI] -- polling da flag --> GM
    SAVE[save.gd] -- lê/escreve tudo --> GM & P & C
```

Características:
- **Polling em `_process`** em vez de sinais (HUD, flags de UI, tradução de textos, grupos).
- **Caminhos relativos** (`$"../Cockpit"`) e `get_first_node_in_group("player")` espalhados.
- **Mostrar/esconder** nós em vez de trocar cenas ou usar uma pilha de UI.
- **Herança** para construções (`Construction`) e estudos (`StudiesUI`) — boa base, mas cada filho duplica o mesmo `_process`.

> [!warning] Dois grupos para o mesmo jogador
> `Player.tscn` está no grupo `"Player"` e a instância no `MainLevel` adiciona `"player"`. `Constructions.gd` usa um, o resto do código usa o outro. Funciona, mas é frágil: padronizar um único grupo (ou injetar a referência).

Próximo: [[Fluxo de Cenas]] · [[Mapa de Scripts]] · [[Arquitetura Alvo]]
