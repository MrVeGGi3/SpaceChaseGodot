---
tags: [design, ui]
---

# Interfaces

## Telas
| Tela | Cena | Script | Notas |
|---|---|---|---|
| Intro (logo) | `scenes/introduction/Introduction.tscn` | `screen/introduction.gd` | Detecta idioma do SO; vai ao menu via Timer |
| Menu principal | `scenes/menu/menu.tscn` | `menu/menu.gd`, `buttons_manager.gd` | Novo Jogo, Continuar, Opções, Sair |
| Seleção de slot | `scenes/SaveLoad/SaveLoadScreen.tscn` | `Data/save_screen.gd` | 3 slots com preview |
| Loading | `scenes/menu/LoadingScreen.tscn` | `loading/loading_screen.gd` | Curiosidades sobre o espaço; tempo fixo (não carrega nada de fato) |
| Jogo | `scenes/level/MainLevel.tscn` | `level/main_level.gd` | Tudo no mesmo nível, mostrado/escondido |
| HUD | dentro de MainLevel (`StatusControl`) | `ui/StatusControl.gd` | Status, recursos, hora, controles de tempo, botões Construções/Estudos |
| Dentro da nave | `scenes/level/InsideSpaceShuttle.tscn` | `level/inside_space_shuttle.gd` | Comer, Beber, Dormir, Música, Cabine, Sair |
| Cabine | `scenes/level/Cockpit.tscn` | `Storage/cockpit.gd` | Radar e botão Decolar |
| Radar | `scenes/level/RadarConditionsList.tscn` | `level/radar_conditions_list.gd` | Zoom no radar; abre o painel de preparação |
| Construções | `ui/panels/constructions/constructions_panel.tscn` | `constructions_panel.gd`, `construction_card.gd` | Um card por tipo |
| Sintetizador | `scenes/HUD/SintetyzeInterfacer.tscn` | `constructions/Sintetizor.gd` | Ver [[Sintetizador]] |
| Estudos | `scenes/HUD/Studies.tscn` + 3 sub-telas | `StudiesInterface.gd`, `studies/*` | Ver [[Estudos]] |
| Pausa | `scenes/HUD/PauseMenu.tscn` | `ui/pause_menu.gd` | Salvar, Carregar, Menu, Voltar |
| Opções | `scenes/HUD/OptionsMenu.tscn` | `ui/options_menu.gd`, `resolution_control.gd`, `SoundControl/audio_control.gd`, `languages_control.gd` | Tela cheia/janela, borda, volume BGM/SFX, idioma |

## Controles
| Ação | Input |
|---|---|
| Andar | Clique **direito** (vai até o ponto) |
| Interagir / posicionar construção | Clique **esquerdo** |
| Pausa / fechar janela | **ESC** |
| (declarados e sem uso) | `start` (Enter), `ação` (X) |

> [!bug] ESC disputado
> O menu de pausa alterna `is_paused` em **todo** ESC, enquanto Construções, Estudos, Radar e Save também fecham com ESC ao mesmo tempo. Resultado: fechar uma janela abre a pausa. Ver [[Bugs Conhecidos#B15]].

## Feito na Fase 3
- Barras de status com cores e contagem até a morte ([[Status do Jogador]]).
- Cards de construção com resumo por estado: ● Prontas (verde) · ● Em construção n (x%) (amarelo, maior %) · ● Quebradas n (x% consertado) (vermelho). Atualiza a cada 0,5 s com o painel aberto.
- Aviso no HUD (abaixo do relógio): imprevistos ativos e **nave sem energia** à noite (o número da energia fica vermelho).

## Ajustes de 2027-01-01
- **Barra de cima:** refeita com contêineres (`StatusHUD/TopBarArea/TopBar`): Obras · hora · data · tempo (play, pausa, acelerar, `1x`) · Estudos. A largura acompanha o texto do idioma e a altura fica acima do botão Entrar do foguete.
- **Cabine:** dois botões transparentes com brilho ciano no hover, como no interior da nave: console do meio = Decolar, tela do radar à esquerda = Radar (depósitos). Voltar fica embaixo, na cor da arte.
- **Preparar a decolagem** (`ui/panels/takeoff/`): um painel só no lugar da lista do radar e da janela do que faltava, aberto pelo console ou pelo radar. Por requisito: progresso, **+100** ou depositar tudo o que couber (o botão diz quanto), ou o recurso que falta; robôs têm atalho para Obras. Embaixo, o resumo e Decolar, que só liga com tudo pronto.
- **Obra a partir da nave:** ao posicionar uma construção, o Barry sai da nave ([[Bugs Conhecidos#B47]]).
- **Obras:** painel refeito no tema de Estudos e da decolagem (`slate_panel.tres`). Cada card mostra para que serve, custo, tempo de obra (já com a Eletrônica), produção por dia, quantidade e estado. Os números vêm de `data/constructions/*.tres`. Sem metal o botão fica desligado e diz **Falta metal**; antes só dava para descobrir ao posicionar, com a obra em vermelho. Ganhou o botão Voltar.
- **Nome único:** o "Robô de Construção" dos cards passou a **Robô de Conserto**, como na lista da decolagem.
- O nível liga o `StatusHUD` ao começar: pode ocultá-lo no editor sem sumir do jogo.
- Botão transparente não pode ter `flat = true`: o Godot deixa de desenhar o brilho.

## Conceitos do GDD ainda não feitos
- Tooltip de estudos "melhorias já realizadas / próximo level" (fig. 2.10) — parcialmente feito.

## Áudio
Barramentos `BGM` e `SFX` (`default_bus_layout.tres`); volume, idioma e modo de tela ajustados em Opções e gravados em `user://settings.cfg` (autoload `Settings`, Fase 4); reaplicados ao abrir o jogo. Sem idioma escolhido, segue o do sistema.
