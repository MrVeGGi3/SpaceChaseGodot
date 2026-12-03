---
tags: [design, arte, checklist]
status: em andamento
atualizado: 2026-12-03
codigo: res://assets/
---

# Guia de Arte

Refazer a arte 2D com IA (Gemini) com **um estilo só**. Hoje cada imagem tem um tamanho (512×512, 474×461, 621×402, 4096×4096…) e cada cena compensa com uma escala diferente; o condensador ainda aparece achatado (escala 0,5 × 0,364).

Regra de ouro: **salve a imagem nova com o mesmo nome e na mesma pasta**. O Godot mantém as referências e nenhuma cena precisa mudar. Se o tamanho ou a proporção mudar, as escalas e colisões das cenas precisam de ajuste (anote na coluna "Ajustar cena" e me avise).

## 1. Decisões de estilo (fechar antes de gerar o resto)
> [!success] Decidido em 2026-12-03 — o bloco de estilo da seção 4 já segue estas escolhas.

- [x] **Vista:** 3/4 de cima (*top-down 3/4*): o mapa é uma grade de 32 px vista de cima.
- [x] **Técnica:** ilustração limpa com contorno (a IA acerta bem e é fácil de limpar).
- [ ] **Paleta:** Marte em ferrugem/laranja/ocre + tecnologia em branco, cinza-azulado e detalhes ciano *(aceita)*. Escrever os hex aqui depois da imagem âncora: `______`
- [x] **Luz:** vinda de cima à esquerda, sombra curta embaixo à direita, em todas as imagens.
- [ ] **Imagem âncora aprovada** (a hidropônica é uma boa primeira): `assets/images/constructions/hydroponics.png`. Toda geração seguinte anexa essa imagem como referência.

## 2. Especificação técnica
| Família | Arquivo (px) | Na tela (px) | Fundo | Observação |
|---|---|---|---|---|
| Construções | 512 de largura máx., proporção da tabela abaixo | ~110–230 | transparente | base apoiada no chão, centralizada, sem sombra cortada |
| Quadros de animação | igual à construção | igual | transparente | **mesmo enquadramento** em todos os quadros |
| Ícones (status, recursos, estudos, ferramentas) | 256 × 256 | 40–120 | transparente | silhueta legível em 40 px; margem de ~8% |
| Fundos e telas cheias | 1920 × 1080 | tela inteira | opaco | a janela base é 1152 × 648 (16:9) |
| Painéis de UI | tamanho da tabela | — | transparente | sem texto desenhado; o texto vem das traduções |

Formato sempre **PNG RGBA**. Nada de texto dentro das imagens (a IA erra as letras e o jogo tem 5 idiomas).

## 3. Pipeline por imagem
1. Gerar no Gemini com o prompt da família (seção 4) + a imagem âncora anexada. Pedir 3–4 variações e escolher uma.
2. **Remover o fundo de verdade.** O Gemini costuma *desenhar* o xadrez da transparência ou um fundo branco. Peça fundo verde chapado (`#00FF00`) e remova depois: GIMP (Cores → Cor para alfa), remove.bg, ou `rembg` (`rembg i entrada.png saida.png`).
3. Recortar até o conteúdo, deixar a margem e redimensionar para o tamanho da tabela.
4. Conferir sobre fundo escuro e claro: sem halo verde/branco nas bordas.
5. Salvar por cima do arquivo antigo (mesmo nome). Abrir o Godot para reimportar.
6. Marcar ✅ na checklist e anotar se a proporção mudou.

## 4. Prompts

Escreva o prompt em **inglês** (o Gemini segue melhor). Gere uma família inteira **na mesma conversa**, para ele manter o estilo.

### Bloco de estilo (colar no começo de todo prompt)
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
```

### Construções
```
[BLOCO DE ESTILO]
Subject: {DESCRIÇÃO}. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about {LARGURA}:{ALTURA}.
```
| Arquivo | {DESCRIÇÃO} | Proporção |
|---|---|---|
| `hydroponics` | a hydroponic greenhouse module: a low rectangular white base with a transparent dome, rows of green lettuce and plants inside, small grow lights | 5:4 |
| `solar_panel` | a ground solar panel array: four dark blue photovoltaic panels on a tilted metal frame | 4:3 |
| `rassor` (minerador) | a small mining rover robot with two drum-shaped digging wheels at front and back and a compact body | 4:3 |
| `repair_robot` | a repair robot station: a boxy maintenance robot with two articulated arms and a tool rack | 1:1 |
| `synthesizer` | a chemical synthesizer machine: a compact module with two pressurized tanks, pipes and a small control screen | 1:1 |
| `water_condenser` | an atmospheric water condenser: a vertical cylindrical tank with cooling fins and a small water gauge | 1:1 |

### Quadros de animação (mesma conversa da construção)
```
Using the attached image as frame 1, draw frame {N} of {TOTAL} of the same object in exactly the same position, size, angle and framing.
Only change: {O QUE MUDA}. Everything else must be pixel-identical.
```
- `repair_robot_1..4`: estágios da obra — 1 = só a fundação e andaimes; 2 = estrutura metálica; 3 = carcaça sem painéis; 4 = completo.
- `water_condenser_1..4`: nível da água no medidor subindo — 1 vazio, 2 um terço, 3 dois terços, 4 cheio.

> [!tip] Consistência entre quadros
> A IA quase nunca mantém o enquadramento idêntico. Gere o quadro completo primeiro e **edite para trás** ("remove the outer panels", "show only the foundation") em vez de pedir quadros do zero. Depois alinhe as camadas no GIMP antes de exportar.

### Construção quebrada (mesma conversa da construção) — *nova*
Desde a Fase 3 as construções quebram mais (manutenção, rajada de vento, tempestade de areia). Gere a versão quebrada **editando a imagem pronta**, nunca do zero:
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
{DANO}. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
```
| Arquivo (`images/constructions/broken/`) | {DANO} |
|---|---|
| `hydroponics` | the dome is cracked, plants are wilted and brown, grow lights off |
| `solar_panel` | two panels cracked and covered in red dust, frame slightly bent |
| `rassor` | one digging drum detached and lying on its side, body dented |
| `repair_robot` | one arm hanging limp, a panel open with loose cables |
| `synthesizer` | one tank dented and leaking vapor, control screen dark |
| `water_condenser` | cooling fins bent, gauge glass cracked, a small puddle stain at the base |

> [!note] O código ainda não usa estes arquivos
> Hoje a quebra aparece só na barra de progresso. Quando as imagens existirem, me avise: a troca de sprite no estado `BROKEN` é pequena.

### Ícones
```
[BLOCO DE ESTILO]
Subject: a simple game UI icon of {OBJETO}. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

| Arquivo | {OBJETO} |
|---|---|
| `resources/energy` | a lightning bolt inside a battery |
| `resources/hydrogen` | a blue gas canister labeled only with a color stripe |
| `resources/metal` | a stack of two metal ingots |
| `resources/organics` | a bowl of fresh green salad |
| `resources/oxygen_tank` | a white oxygen tank with a cyan valve |
| `resources/water` | a water droplet |
| `status/satiety` | a stomach with a fork (hunger) |
| `status/hydration` | a glass of water |
| `status/rest` | a crescent moon with "Zzz" drawn as shapes, not letters |
| `status/sanity` | a stylized head with a small brain or swirl |
| `status/oxygen_tank` | an astronaut oxygen mask |
| `studies/botany` | a sprouting leaf in a test tube |
| `studies/electronics` | a microchip |
| `studies/metallurgy` | a gear over an anvil |
| `studies/book` | an open book |
| `studies/clock` | a round clock |
| `tools/hammer` | a hammer and a wrench crossed |
| `tools/repair_robot` *(nova)* | the head of a small boxy repair robot with one cyan eye (usado na linha "Robôs" das obras) |
| `events/wind_gust` *(nova)* | three curved wind lines blowing small pebbles |
| `events/power_outage` *(nova)* | a lightning bolt crossed out, dark red |
| `events/sandstorm` *(nova)* | a swirling orange dust cloud over a small sun |
| `events/oxygen_leak` *(nova)* | an oxygen tank with a crack and white gas escaping |

Os ícones de imprevistos (`icons/events/`) vão no aviso do HUD; hoje o aviso é só texto com ⚠.

### Interior da nave (objetos clicáveis, `normal` + `hovered`)
```
[BLOCO DE ESTILO]
Subject: {OBJETO} inside a spaceship cabin, seen from the same angle as the attached cabin image.
```
Gerar `normal` primeiro; o `hovered` é a mesma imagem com contorno ciano brilhante — **faça no editor de imagem** (contorno/brilho externo), não regere.

| Arquivo | {OBJETO} |
|---|---|
| `objects/*/eat` | a food dispenser with a tray of space food |
| `objects/*/drink` | a water dispenser with a cup |
| `objects/*/sleep` | a sleeping bag/bunk strapped to the wall |
| `objects/*/fun` | a small music player with headphones |

### Fundos e telas cheias
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image,
{CENA}. Leave the {ÁREA} calm and low-detail so UI can sit on top. No text.
```

| Arquivo | {CENA} | {ÁREA} |
|---|---|---|
| `backgrounds/space_background` (menu) | Mars seen from orbit, stars, a thin atmosphere glow | left third |
| `backgrounds/space_shuttle` (interior) | interior of a small spaceship cabin with a bunk, food and water dispensers and a console | center |
| `cockpit/cockpit` | spaceship cockpit with a large window showing the Martian surface and control panels | bottom third |
| `backgrounds/mars_i`, `mars_ii` (carregamento) | Martian landscape with a small rover in the distance | bottom quarter |
| `radar/radar` | circular green radar screen, empty, with grid rings | center |

### Chão de Marte (mapa) — *novo*
O mapa não tem fundo. Uma textura que repete sem emenda resolve:
```
Seamless tileable texture of red Martian ground seen from directly above (top-down), for a 2D game map.
Fine reddish-orange sand with scattered small pebbles, a few darker rocks and very subtle shallow craters.
Same illustrated style as the attached image: flat colors, soft cel shading, light from the top-left.
Low contrast so buildings stand out on top. No objects, no text, square image, edges must tile seamlessly.
```
Exportar 1024×1024 e conferir a emenda no GIMP (Filtros → Mapa → Ladrilho sem costura) antes de usar. Arquivo: `images/backgrounds/mars_ground.png`.

### Jogador (Barry) — *novo*
```
[BLOCO DE ESTILO]
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack
oxygen tank with cyan lights. Friendly proportions, slightly large helmet. {POSE}.
```
| Arquivo (`sprites/player/`) | {POSE} |
|---|---|
| `idle_down` | standing still, facing the camera |
| `idle_up` | standing still, back to the camera |
| `idle_side` | standing still, facing right (a esquerda é o espelho) |
| `walk_{down,up,side}_1..4` | walk cycle frame N of 4, same framing as the idle image |

Gerar o `idle_down` primeiro e usar como referência dos outros. Os quadros de caminhada seguem a dica de consistência acima.

## 5. Checklist

Legenda de "Ajustar cena": proporção mudou → as escalas/colisões dessa cena precisam ser refeitas.

### Construções e animações
| ✓ | Arquivo | Usado em | Hoje (px) | Ajustar cena |
|---|---|---|---|---|
| [ ] | `images/constructions/hydroponics.png` | hydroponics, painel de construções | 500×500 | |
| [ ] | `images/constructions/solar_panel.png` | solar_panel, painel | 295×218 | |
| [ ] | `images/constructions/rassor.png` (no mapa) | miner_robot, painel | 264×191 | |
| [ ] | `images/constructions/miner_robot.png` (só HUD) | main_level | 410×199 | |
| [ ] | `images/constructions/repair_robot.png` | repair_robot, painel | 474×461 | |
| [ ] | `images/constructions/synthesizer.png` | synthesizer, painel | 500×500 | |
| [ ] | `images/constructions/water_condenser.png` | painel | 621×402 | sim (hoje achatado) |
| [ ] | `sprites/repair_robot/repair_robot_1..4.png` | repair_robot | 474×461 | |
| [ ] | `sprites/water_condenser/water_condenser_1..4.png` | water_condenser | 621×402 | sim |
| [ ] | `sprites/space_shuttle.png` (nave no mapa) | space_shuttle | 377×661 | |
| [ ] | `images/test/astronaut.png` (jogador, provisório) | player | 351×351 | sim |

### Ícones
| ✓ | Arquivo | Usado em | Hoje (px) |
|---|---|---|---|
| [ ] | `icons/resources/` energy, hydrogen, metal, organics, oxygen_tank, water | HUD, sintetizador, slots | 512×512 |
| [ ] | `icons/status/` satiety, hydration, rest, sanity, oxygen_tank | HUD | 512×512 |
| [ ] | `icons/studies/` botany, electronics, metallurgy | HUD, estudos | ~450×400 |
| [ ] | `icons/studies/` book, clock | HUD | 512×512 |
| [ ] | `icons/tools/hammer.png` | HUD | 512×512 |
| [ ] | `icons/resolutions/` black_square, minimize, square, stretch | opções | 512×512 |

### Botões e UI
| ✓ | Arquivo | Usado em | Hoje (px) |
|---|---|---|---|
| [ ] | `buttons/status_hud/normal/` play, pause, forward | HUD (tempo) | ~150×120 |
| [ ] | `buttons/status_hud/hovered/` play, pause, forward | HUD | ~230×200 |
| [ ] | `buttons/cockpit/take_off_button.png`, `cockpit_check.png` | cockpit | 184×100, 243×244 |
| [ ] | `images/ui/player_status_background.png` | HUD, pausa | 1125×159 |
| [ ] | `images/ui/resources_background.png` | HUD | 1006×248 |
| [ ] | `images/ui/constructions/construction_description.png` | painel, opções | 662×377 |
| [ ] | `images/ui/constructions/construction_icon_idle.png` | painel de construções | 522×478 |
| [ ] | `icons/studies/ui/base_button_icon.png` | HUD | 616×405 |

> [!note] Botões `hovered` e `normal`
> Hoje têm tamanhos diferentes (o botão "pula" ao passar o mouse). Os novos devem ter **o mesmo tamanho** nos dois estados.

### Cenas e fundos
| ✓ | Arquivo | Usado em | Hoje (px) |
|---|---|---|---|
| [ ] | `backgrounds/space_background.png` | menu principal | 1312×887 |
| [ ] | `backgrounds/space_shuttle.png` | interior da nave | 500×500 |
| [ ] | `images/objects/normal/` + `hovered/` eat, drink, sleep, fun (8) | interior da nave | ~500×450 |
| [ ] | `cockpit/cockpit.png` | cockpit | 955×607 |
| [ ] | `radar/radar.png` | radar | 711×715 |
| [ ] | `backgrounds/mars_i.jpeg`, `mars_ii.jpeg` | tela de carregamento | 292×180, 330×163 |

### Não gerar com IA
- **Bandeiras** (`icons/languages/`): a IA erra os detalhes. Usar um pacote de bandeiras de domínio público ou licença livre (ex.: *flag-icons*, MIT) no mesmo tamanho.
- **Logo** `images/introduction/veggi3_logo.png`: é a sua marca; manter.
- **Modelos 3D** (`models/`) e quadros da tela de carregamento (`models/loading/`): fora deste escopo.

### Sem uso (apagados em 2026-12-03; recuperáveis pelo git)
`icons/mouse/*` (3), `images/backgrounds/cabin_space_shuttle.png`, `images/backgrounds/mars_desert.jpg`, `images/buttons/interact/base_button.png`, `images/ui/constructions/construction_icon_hover.png`, `sprites/repair_robot/repair_robot_5.png`, `videos/*.mp4`.

### Faltando (o jogo não tem) — prompts na seção 4
| ✓ | Arquivo | Prompt | Precisa de código |
|---|---|---|---|
| [ ] | `images/backgrounds/mars_ground.png` | Chão de Marte | sim (fundo do mapa) |
| [ ] | `sprites/player/idle_*`, `walk_*` | Jogador (Barry) | sim (animações) |
| [ ] | `images/constructions/broken/*` (6) | Construção quebrada | sim (sprite no `BROKEN`) |
| [ ] | `icons/events/*` (4) | Ícones | sim (aviso do HUD) |
| [ ] | `icons/tools/repair_robot.png` | Ícones | sim (linha de robôs) |

## 6. Licença
Antes de publicar ou vender, conferir os termos de uso do Gemini para imagens geradas e guardar os prompts usados (esta nota já serve de registro).
