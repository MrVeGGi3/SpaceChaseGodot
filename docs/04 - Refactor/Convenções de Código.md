---
tags: [refactor, convencoes]
status: proposta
---

# Convenções de Código

Base: [GDScript style guide oficial](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html).

## Nomes
| Elemento | Padrão | Exemplo |
|---|---|---|
| Arquivos e pastas | `snake_case` | `water_condenser.gd`, `water_condenser.tscn` |
| `class_name` | `PascalCase` | `WaterCondenser` |
| Funções, variáveis | `snake_case` | `try_spend()`, `build_minutes` |
| Privados | prefixo `_` | `_update_bar()` |
| Constantes, enums | `UPPER_SNAKE_CASE` | `MAX_SPEED`, `State.BROKEN` |
| Sinais | passado | `state_changed`, `resource_depleted` |
| Handlers de sinal | `_on_<emissor>_<sinal>` | `_on_build_button_pressed` |
| IDs de dados | `StringName` | `&"oxygen"`, `&"hydroponics"` |
| Chaves de tradução | `UPPER_SNAKE_CASE`, sem espaço | `NO_ITEMS_TO_FLIGHT` |

Idioma dos identificadores: ver [[ADR-003 Identificadores em inglês]].

## Glossário de renomeação
> [!success] Aplicado na Fase 2.9 ([[ADR-003 Identificadores em inglês]]). Mantido como referência para ler código e saves antigos.

| Atual | Novo |
|---|---|
| `oxigen`, `oxigen_tank` | `oxygen`, `oxygen_tank` |
| `hidrogen` | `hydrogen` |
| `Sintetizor`, `Sintetyzor`, `Syntetizor`, `Sintetizator` | `Synthesizer` |
| `Hidroponics`, `Hidroponic` | `Hydroponics` |
| `ConstructRobot`, `FixRobot`, `ConstructionRobot`, `ConsertRobot` | `RepairRobot` |
| `manutence` | `maintenance` |
| `crazyness` | `sanity` (100 = são) |
| `sleepy` | `rest` ou `fatigue` (definir direção da escala) |
| `thirsty`, `hungry` | `hydration`, `satiety` |
| `instancied` | `placed` |
| `acess_type` | `is_new_game` |
| `iron_earnt`, `organics_earnt`, `water_earnt` | `stored` (no `Producer`) |
| `characther/` | `player/` |
| `Mechnics`, `Metalurgic` | `Metallurgy` |
| `Voltar`, `Apagar` (nós) | `BackButton`, `ClearButton` |
| `StudiesUI`, `*StudiesUI`, `interface_type` | `StudyPanel`, `*Panel`, `study: StringName` |
| `Sintetizor` (painel) | `SynthesizerPanel` |
| `DataManipulator`, `SaveLoadMainGame` | `SaveSlotView`, `SaveLoadPanel` |
| `game_type`, `can_activate_sint_ui` | `difficulty`, `synthesizer_requested` |
| `bonus_metal_increase` etc. | `metallurgy_bonus`, `botany_bonus`, `electronics_bonus` |

## Regras
- **Tipagem estática** em tudo (`var x: float`, `func f() -> void`). Ligar `untyped_declaration` como warning em *Project Settings → Debug → GDScript*.
- **Sem `_process` para atualizar UI.** Use sinais.
- **Sem caminhos `$"../.."`.** Dependências por `@export` ou injeção pelo pai.
- **Sem números de balanceamento no código.** Vão para `data/`.
- **`@export` não é sobrescrito no `_ready`.** Ou é configurável no inspector, ou é constante.
- **Sem `print` em código de produção.** Use `push_warning`/`push_error` ou um logger com nível.
- **Setters para invariantes** (`clampf` em status e recursos).
- Uma classe por arquivo; arquivo com o mesmo nome da classe em `snake_case`.

## Commits
`tipo(escopo): descrição` — tipos: `fix`, `feat`, `refactor`, `chore`, `docs`, `test`, `balance`.
Ex.: `fix(miner): coletar soma em metal, não em iron`.
