---
tags: [arquitetura, referencia]
---

# Mapa de Scripts

Caminhos relativos a `Space Chase 2.0/` (`res://`). **Linhas** aproximadas. Coluna *Refactor* indica o destino proposto em [[Arquitetura Alvo]].

## Núcleo
| Script | Linhas | Responsabilidade | Refactor |
|---|---|---|---|
| `scripts/Global/GameManager.gd` | 118 | Recursos, relógio, contagem de construções, bônus, flags de UI, vitória | Quebrar em `GameState`, `TimeManager`, `ResourceStore` |
| `scripts/Global/InstantiateConstructionsManager.gd` | 99 | Placement de construções | `BuildPlacer` (nó no nível, não autoload) |
| `scripts/level/main_level.gd` | 211 | Relógio, perda de status, O₂, contagem de morte, init/load | `TimeManager` + `SurvivalSystem` |
| `scripts/characther/player.gd` | 113 | Movimento por clique, valores de status, limites | `Player` (movimento) + `Vitals` (Resource/componente) |

## Níveis / espaços
| Script | Responsabilidade |
|---|---|
| `scripts/level/inside_space_shuttle.gd` | Ações comer/beber/dormir/música, sons |
| `scripts/objects/SpaceShuttle.gd` | Área de entrada na nave |
| `scripts/Storage/cockpit.gd` | Cabine, botão decolar |
| `scripts/level/radar_conditions_list.gd` | Radar (abrir/fechar, contador de robôs) |
| `scripts/check_box_win_condition.gd` | Checkboxes de vitória, seta flags no GameManager |
| `scripts/Storage/important_nodes_storage.gd` | Injeta nós no autoload de construções |

## Construções
| Script | Responsabilidade |
|---|---|
| `scripts/constructions/Constructions.gd` | Classe base `Construction`: tempos, flags, botões |
| `ConstructRobot.gd` · `MinerRobot.gd` · `Hidroponics.gd` · `SolarPanel.gd` · `WaterCondenser.gd` · `SintetyzorCons.gd` | Subclasses; `_process` quase idêntico em todas |
| `scripts/constructions/Sintetizor.gd` | UI do sintetizador (herda `Construction` sem motivo) |
| `scripts/constructions/SpawnButton.gd` | Botões "Construir" e limites |
| `scripts/constructions/time_cons_audio_set.gd` | Pausa/retoma som de obra ao pausar o tempo |
| `scripts/constructions/ProgressBar/*.gd` (7) | Barra de progresso por construção; só o robô troca sprite |

## Estudos
| Script | Responsabilidade |
|---|---|
| `scripts/studies/studies.gd` | Base `StudiesUI`: XP, foco, níveis, textos |
| `studies/Botanics/botanics_interface.gd` · `Electronics/electronic_interface.gd` · `Mechanics/mechanics_studies_ui.gd` | Subclasses quase idênticas |
| `scripts/StudiesInterface.gd` | Tela-menu dos estudos |

## UI / menus
| Script | Responsabilidade |
|---|---|
| `scripts/ui/StatusControl.gd` | HUD, controle de tempo |
| `scripts/ui/constructionsUI.gd` | Painel de construções (quantidades) |
| `scripts/ui/pause_menu.gd` | Pausa |
| `scripts/ui/options_menu.gd` · `resolution_control.gd` · `SoundControl/audio_control.gd` · `languages_control.gd` | Opções |
| `scripts/menu/menu.gd` · `buttons_manager.gd` | Menu principal |
| `scripts/screen/introduction.gd` | Splash + idioma |
| `scripts/loading/loading_screen.gd` | Loading com curiosidades |
| `scripts/ui/Mouse.gd` · `MouseCursor.gd` | Tutorial de mouse / cursor (praticamente vazios) |
| `scripts/effects/status_background_effect.gd` | Vazio |

## Save
| Script | Responsabilidade |
|---|---|
| `Data/save.gd` (`DataManipulator`) | Serializa/desserializa tudo; preview de slot |
| `Data/save_screen.gd` | Seleção de slot no menu |
| `scripts/GameSaveLoadScreen.gd` (`SaveLoadMainGame`) | Salvar/carregar dentro do jogo |

## Localização
`scripts/localization/*.gd` (9 scripts) — cada um seta `label.text = tr("KEY")` **todo frame**. Ver [[Localização]].

## Diversos
| Script | Responsabilidade |
|---|---|
| `scripts/planets/planet_rotation.gd` | Rotação de planeta no menu |
| `Assets/models/loading/rover_rotation.gd` | Rotação do rover 3D no loading (script dentro de Assets) |

## Scripts vazios ou mortos (candidatos a remoção)
- `scripts/effects/status_background_effect.gd` (só `extends`)
- `scripts/ui/MouseCursor.gd`
- `GameManager.set_construction_status()` — atribui ao parâmetro, não faz nada
- `InstantiateConstructionsManager._add_game_manager_number()` — nunca chamado
- `inside_space_shuttle._set_add_status_per_action()` — nunca chamado
