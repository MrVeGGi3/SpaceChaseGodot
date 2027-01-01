---
tags: [arquitetura, referencia]
atualizado: 2026-12-03
---

# Mapa de Scripts

Caminhos relativos a `Space Chase 2.0/` (`res://`), depois da Fase 2 ([[ADR-003 Identificadores em inglês]]). Cena e script ficam lado a lado (`x.tscn` + `x.gd`). O mapa anterior ao refactor está no histórico do git (commit `d5c822e`) e em [[Visão Geral da Arquitetura]].

## Autoloads
| Autoload | Script | Papel |
|---|---|---|
| `TimeManager` | `autoload/time_manager.gd` | Relógio (1 s real = 1 min de jogo), velocidades 1/2/4/8×, pausa; sinal `tick(minutes)` |
| `ResourceStore` | `autoload/resource_store.gd` | Estoque de recursos; `try_spend`, `try_exchange`; sinal `changed` |
| `ConstructionSystem` | `autoload/construction_system.gd` | Catálogo (`data/constructions/*.tres`), registro das colocadas, limites, designação de robôs de conserto |
| `GameManager` | `autoload/game_manager.gd` | Dados da partida: slot, novo jogo, dificuldade (`difficulty_profile()`), bônus de estudo, consertos da nave |
| `SaveSystem` | `autoload/save_system.gd` | Save versionado com migração ([[ADR-002 Save versionado em user]]) |
| `UIStack` | `autoload/ui_stack.gd` | Dono do ESC: fecha o painel do topo ou abre a pausa |
| `Settings` | `autoload/settings.gd` | Opções do jogador (volume, idioma, tela) em `user://settings.cfg` |
| `FontFallback` | `autoload/font_fallback.gd` | Fontes reserva em chinês e russo (na Web não há fontes do sistema) |

## Dados (`data/`)
`ConstructionData`, `ProductionData`, `StudyData`, `SynthesisRecipe`, `VitalsConfig`, `VictoryConfig`, `GameStartConfig`, `DifficultyProfile`, `GameEventData` — scripts de Resource; os valores ficam nos `.tres` de `data/constructions/`, `data/studies/`, `data/synthesis/`, `data/balance/`, `data/difficulty/` e `data/events/` ([[ADR-001 Dados de balanceamento em Resources]]).

## Entidades (`entities/`)
| Script | Classe | Papel |
|---|---|---|
| `player/player.gd` | `Player` | Movimento por clique; dono dos `Vitals`; salva posição e status |
| `player/vitals.gd` | `Vitals` | Status 0–100 com clamp, contagem de minutos zerados, sinal `changed` |
| `constructions/construction.gd` | `Construction` | Construção genérica (`enum State`), obra, manutenção, produção, coleta |
| `constructions/*.tscn` | — | Visual de cada tipo (hidropônica, minerador, robô de conserto, painel, sintetizador, condensador) |
| `ship/space_shuttle.gd` | — | Nave no mapa: área de entrada |

## Sistemas (`systems/`)
| Script | Classe | Papel |
|---|---|---|
| `survival_system.gd` | `SurvivalSystem` | Perdas de status por tick, O₂ dentro/fora, ações (comer, beber, dormir, música), Game Over |
| `event_director.gd` | `EventDirector` | Imprevistos: sorteio pela dificuldade, quebra/parada de construções, dreno de recursos, aviso no HUD, save em `events` |
| `build_placer.gd` | `BuildPlacer` | Modo de colocação com o mouse (grade de 32 px), ESC cancela |

## Níveis (`levels/`)
| Script | Papel |
|---|---|
| `main_level.gd` | Monta a partida (novo jogo ou carregar), liga sistemas, trata Game Over |
| `inside_space_shuttle.gd` | Interior da nave: comer, beber, dormir, música |
| `cockpit.gd` | Cabine: abrir radar, decolar |
| `radar_conditions_list.gd` | Condições de vitória e depósitos de metal/H₂ |

## UI (`ui/`)
| Pasta | Scripts | Papel |
|---|---|---|
| `hud/` | `status_hud.gd`, `status_background_effect.gd` | Status, recursos, relógio e controles de tempo |
| `panels/constructions/` | `constructions_panel.gd`, `build_buttons.gd` | Lista de construções, contagem e botões "Construir" |
| `panels/studies/` | `studies_panel.gd`, `study_panel.gd` (`StudyPanel`), `botany_panel.gd`, `metallurgy_panel.gd`, `electronics_panel.gd` | Estudos: lista e um painel por área (`study: StringName`) |
| `panels/synthesizer/` | `synthesizer_panel.gd` (`SynthesizerPanel`) | Conversões do sintetizador |
| `panels/save_load/` | `save_load_panel.gd` (`SaveLoadPanel`), `save_slot_view.gd` (`SaveSlotView`) | Salvar/carregar dentro do jogo; prévia de slot |
| `panels/pause/` | `pause_menu.gd` (`PauseMenu`) | Pausa |
| `panels/options/` | `options_menu.gd`, `audio_control.gd`, `resolution_control.gd`, `language_control.gd` | Opções (usadas no menu e na pausa) |
| `panels/end_screen/` | `end_screen.gd` (`EndScreen`) | Game Over / Vitória |
| `menus/intro/` | `introduction.gd` | Logo e idioma inicial |
| `menus/main_menu/` | `main_menu.gd` (`MainMenu`), `menu_buttons.gd`, `slot_select_screen.gd`, `planet_rotation.gd` | Menu principal e escolha de slot |
| `menus/loading/` | `loading_screen.gd`, `rover_rotation.gd` | Tela de carregamento |
| `themes/` | — | Temas `.tres` da UI |

## Outros
- `localization/space_chase.csv` (+ `.xlsx` fonte) → `.translation` por idioma ([[Localização]]).
- `assets/` — arte, áudio, fontes, modelos; sem scripts.
- `tests/` — suíte headless (`tools/run_tests.sh`, em 3 processos, sem tocar nos saves reais; arquivo de teste que não carrega conta como falha); `tests/fixtures/legacy_saves/` guarda saves v0.
