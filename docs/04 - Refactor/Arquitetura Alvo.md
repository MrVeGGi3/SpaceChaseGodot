---
tags: [refactor, arquitetura]
status: proposta
---

# Arquitetura Alvo

> [!note] Princípios
> 1. **Dados ≠ lógica ≠ apresentação.** Números vivem em `.tres`; regras em sistemas; UI só escuta sinais.
> 2. **Sinais para cima, chamadas para baixo.** Nenhum nó busca outro por caminho relativo.
> 3. **Um dono por estado.** Pausa, tempo, recursos — cada um tem um único serviço responsável.
> 4. **Tudo que é salvo sabe se salvar** (`to_dict` / `from_dict`).

## Autoloads

| Autoload | Responsabilidade | API principal |
|---|---|---|
| `TimeManager` | Relógio do jogo, velocidade, pausa | `speed`, `paused`, `advance(minutes)`, `now() -> GameTime`; sinais `tick(game_minutes)`, `hour_changed`, `day_changed` |
| `ResourceStore` | Estoque de recursos | `amount(id)`, `add(id, v)`, `can_afford(cost)`, `try_spend(cost) -> bool`; sinal `changed(id, value)` |
| `GameSession` | Dados da partida: slot, dificuldade, progresso de vitória | `difficulty: DifficultyProfile`, `slot`, `ship_repairs` |
| `SaveSystem` | Serializar/desserializar a sessão | `save(slot)`, `load(slot)`, `peek(slot) -> SlotInfo` |
| `EventBus` *(opcional)* | Sinais globais de jogo | `game_over(reason)`, `victory()`, `construction_completed(c)` |

> [!tip] Simulação dirigida pelo `TimeManager`
> Sistemas não usam `delta` diretamente: escutam `TimeManager.tick(game_minutes)`. Assim, **dormir** (`advance(800)`) avança construções, produção e status de uma vez, e acelerar o tempo não acelera a UI.

## Dados (Resources)

```gdscript
# res://data/constructions/construction_data.gd
class_name ConstructionData extends Resource
@export var id: StringName              # &"hydroponics"
@export var display_name_key: String    # "CONS_HIDROPONIC"
@export var icon: Texture2D
@export var scene: PackedScene
@export var cost: Dictionary = {&"metal": 20.0}
@export var build_minutes: float = 60.0
@export var maintenance_interval: float = 20000.0
@export var repair_minutes: float = 20.0
@export var max_count: int = 5
@export var production: ProductionData   # opcional

# res://data/constructions/production_data.gd
class_name ProductionData extends Resource
@export var resource_id: StringName
@export var rate_per_minute: float
@export var min_collect: float
@export var max_storage: float
@export var auto_deposit: bool = false   # painel solar: direto no estoque
@export var active_hours := Vector2i(0, 24)
@export var consumes: Dictionary = {}    # condensador: {&"energy": 0.1/60}
```

Outros: `StudyData` (níveis, XP, bônus), `SynthesisRecipe` (entradas, saídas), `DifficultyProfile` (multiplicadores), `VitalsConfig` (perdas e limites de morte).

## Entidades

```mermaid
classDiagram
    class Construction {
      +data: ConstructionData
      +state: State
      +progress: float
      +work(minutes, boost)
      +to_dict()
      +from_dict(d)
      signal state_changed
    }
    class Producer {
      +stored: float
      +collect() float
    }
    class Vitals {
      +values: Dictionary
      +depleted_minutes: Dictionary
      +apply(minutes, config)
      signal changed(id, value)
      signal died(reason)
    }
    class Player {
      +vitals: Vitals
      +move_to(pos)
    }
    Construction o-- Producer
    Player o-- Vitals
```

```gdscript
enum State { PLACING, PENDING, BUILDING, ACTIVE, BROKEN, REPAIRING }
```

Uma **única cena base** `construction.tscn` (sprite, área, barra, botões) + `ConstructionData`. Variações visuais (animação do robô) por cena herdada.

## Sistemas (nós no MainLevel)
| Sistema | Faz |
|---|---|
| `SurvivalSystem` | Aplica perdas aos `Vitals` a cada tick; O₂ dentro/fora; dispara Game Over |
| `ConstructionSystem` | Registro das construções; limites; boost de robôs; robôs trabalhando sozinhos |
| `BuildPlacer` | Placement com mouse (substitui o autoload atual) |
| `StudySystem` | XP, níveis, bônus aplicados como modificadores |
| `EventDirector` | Imprevistos conforme a dificuldade |
| `VictoryTracker` | Estado das condições de vitória; sinal para o radar |

## UI
- `UIStack` (autoload, `process_mode = ALWAYS`): painéis chamam `UIStack.register(self, close)` uma vez; a pilha segue a visibilidade (aparecer = topo, sumir = sai). ESC chama o `close` do topo; com a pilha vazia emite `cancel_on_empty` (o `PauseMenu` abre a pausa). `watch_window(w)` repassa o ESC de janelas embutidas. Modos que precisam do ESC antes (o `BuildPlacer`) o consomem no próprio `_unhandled_input`, que roda antes do autoload.
- Painéis escutam sinais (`ResourceStore.changed`, `Vitals.changed`) em vez de `_process`.
- Textos por chave de tradução no próprio nó.

## Estrutura de pastas
> [!success] Implementada na Fase 2.9 — detalhe por arquivo em [[Mapa de Scripts]]. `game_session.gd` ainda é `game_manager.gd`; `assets/` usa `snake_case` (exceto arquivos de modelos 3D).

```
res://
├── autoload/          time_manager.gd, resource_store.gd, game_session.gd, save_system.gd, ui_stack.gd
├── data/
│   ├── constructions/ *.tres + scripts de Resource
│   ├── studies/
│   ├── synthesis/
│   ├── difficulty/
│   └── balance/       vitals_config.tres, start_resources.tres
├── entities/
│   ├── player/
│   ├── constructions/ construction.tscn/.gd, producer.gd, variantes
│   └── ship/
├── systems/           survival, construction, study, event_director, victory
├── ui/
│   ├── hud/
│   ├── panels/        constructions, studies, synthesizer, pause, options, save_load
│   └── menus/         intro, main_menu, loading
├── levels/            main_level.tscn
├── assets/            art, audio, fonts, models (sem scripts)
├── localization/      .csv + .translation
└── tests/
```

Relacionado: [[Plano de Refactor]], [[Convenções de Código]].
