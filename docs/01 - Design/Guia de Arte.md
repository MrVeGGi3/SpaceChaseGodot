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
1. Copiar o prompt pronto de [[Prompts de Arte]] e anexar a imagem indicada (📎). Pedir 3–4 variações e escolher uma.
2. **Remover o fundo de verdade.** O Gemini costuma *desenhar* o xadrez da transparência ou um fundo branco. Peça fundo verde chapado (`#00FF00`) e remova depois: GIMP (Cores → Cor para alfa), remove.bg, ou `rembg` (`rembg i entrada.png saida.png`).
3. Recortar até o conteúdo, deixar a margem e redimensionar para o tamanho da tabela.
4. Conferir sobre fundo escuro e claro: sem halo verde/branco nas bordas.
5. Salvar por cima do arquivo antigo (mesmo nome). Abrir o Godot para reimportar.
6. Marcar ✅ na checklist e anotar se a proporção mudou.

## 4. Prompts
Todos os prompts estão prontos, um por arquivo, em **[[Prompts de Arte]]**: é só anexar a imagem indicada e colar. A ordem de geração é a da nota (âncora → construções → animações → quebradas → ícones → fundos → interior → chão → Barry).

> [!tip] Consistência entre quadros
> A IA quase nunca mantém o enquadramento idêntico. Gere o quadro completo primeiro e **edite para trás**, anexando sempre o último quadro. Alinhe as camadas no GIMP antes de exportar.

> [!note] Construções quebradas e ícones de imprevistos
> O código ainda não usa `images/constructions/broken/*` nem `icons/events/*`. Quando as imagens existirem, me avise: trocar o sprite no estado `BROKEN` e pôr o ícone no aviso do HUD é pequeno.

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

### Faltando (o jogo não tem) — prompts em [[Prompts de Arte]]
| ✓ | Arquivo | Prompt | Precisa de código |
|---|---|---|---|
| [ ] | `images/backgrounds/mars_ground.png` | Chão de Marte | sim (fundo do mapa) |
| [ ] | `sprites/player/idle_*`, `walk_*` | Jogador (Barry) | sim (animações) |
| [ ] | `images/constructions/broken/*` (6) | Construção quebrada | sim (sprite no `BROKEN`) |
| [ ] | `icons/events/*` (4) | Ícones | sim (aviso do HUD) |
| [ ] | `icons/tools/repair_robot.png` | Ícones | sim (linha de robôs) |

## 6. Licença
Antes de publicar ou vender, conferir os termos de uso do Gemini para imagens geradas e guardar os prompts usados (esta nota já serve de registro).
