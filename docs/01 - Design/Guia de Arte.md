---
tags: [design, arte, checklist]
status: em andamento
atualizado: 2026-12-07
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
- [x] **Imagem âncora aprovada** (2026-12-03; a hidropônica): `assets/images/constructions/hydroponics.png`. Toda geração seguinte anexa essa imagem como referência.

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
> Ligados no código desde 2026-12-07: `broken_texture` em `data/constructions/*.tres` e `icon` em `data/events/*.tres`. Imprevisto novo: gerar o ícone em `icons/events/` e preencher o `icon` do `.tres`.

## Lote 1 (2026-12-03)
25 imagens importadas com `tools/import_art.py` (originais em `art_source/`, fora do projeto Godot e do git). Cada construção foi encaixada no **mesmo tamanho de tela da antiga**, então as cenas não mudaram; quadros e versões quebradas usam o mesmo recorte da imagem pronta (ficam alinhados). Fundos em 1920×1080; menu, cabine, interior e carregamento ajustados para escala 0,6.

**Refazer / pendente:**
- [ ] `idle_down`: restos verdes da estufa dos dois lados.
- [ ] `idle_side`: saiu de costas (igual ao `idle_up`). Prompt corrigido para perfil.
- [ ] Barry em cima de um ladrilho laranja de chão em todas as poses. Prompt corrigido (sem chão).
- [x] Fumaça/vapor das quebradas (`rassor`, `synthesizer`) e o vidro da `hydroponics` quebrada ficaram esverdeados (semitransparentes sobre o verde). Aceitável; se incomodar, pedir "smoke in dark grey, fully opaque cartoon puffs". *(2026-12-09: neutralizado nos PNGs.)*
- [ ] `water_condenser_1..4` (só a imagem do painel foi trocada; no mapa o condensador ainda usa os quadros antigos).
- [x] Interior da nave: cama, dispensers e console do fundo viraram áreas clicáveis (brilho ciano no hover, dica traduzida). Objetos antigos apagados.
- [x] Nave no mapa (`sprites/space_shuttle.png`) trocada no lote 2.
- [ ] Cabine: conferir no editor se os botões do radar e de decolar caem no lugar certo do desenho novo.

## Lote 2 (2026-12-07)
24 imagens importadas: 20 ícones, `broken/repair_robot`, radar, nave no mapa. Ícones no tamanho dos antigos (512² e os de estudos no recorte de antes); `icons/events/` e `icons/tools/repair_robot.png` são novos (512²). A quebrada do robô usa o recorte do `repair_robot` intacto (alinhada). Radar virou fundo 1920×1080: `radar_conditions_list` em escala 0,6 centralizada.

O importador agora zera uma moldura de 6 px depois do chroma key: alguns originais têm uma linha de ruído na borda que entrava no recorte e encolhia o ícone (vazamento, tempestade, apagão, martelo).

**Refazer / pendente:**
- [x] `icons/resources/energy` e `hydrogen`: saíram como a estufa (o Gemini copiou a âncora anexada). Refeitos anexando `metal.png` e importados.
- [x] Nave no mapa: veio com um pedaço de chão; a borda dele ficou amarelo-esverdeada mesmo com o verde tirado de tudo. Prompt corrigido ("no ground"). Encaixada à mão na pegada da antiga (altura 440, base em y=498, centro x=201 na tela de 377×661) para as colisões continuarem valendo. *(2026-12-09: chão recolorido no PNG e nave reduzida para 0,95 na cena. Reimportar o original desfaz o retoque.)*
- [ ] `water_condenser_4` gerado, guardado em `art_source/` até sair `_1..3` (trocar os quatro juntos e ajustar a cena).
- [x] Código: `ConstructionData.broken_texture` troca o sprite quando quebrada/em conserto (escala uniforme: o condensador quebrado não fica achatado); `GameEventData.icon` na frente de cada aviso do HUD (sem energia usa o de apagão; a recicladora fica com "⚠"); ícone do robô na linha de robôs.

### Usar o importador nas próximas
```
tools/import_art.py sprite art_source/X.jpeg images/constructions/X.png 500x500
tools/import_art.py frames 474x461 art_source/completo.jpeg:sprites/a_4.png art_source/q1.jpeg:sprites/a_1.png
tools/import_art.py background art_source/X.jpeg images/backgrounds/X.png
```
Conferência visual sem abrir o editor: `res://tools/capture.gd` (renderiza cenas para PNG).

## 5. Checklist

Legenda de "Ajustar cena": proporção mudou → as escalas/colisões dessa cena precisam ser refeitas.

### Construções e animações
| ✓ | Arquivo | Usado em | Hoje (px) | Ajustar cena |
|---|---|---|---|---|
| [x] | `images/constructions/hydroponics.png` | hydroponics, painel de construções | 500×500 | |
| [x] | `images/constructions/solar_panel.png` | solar_panel, painel | 295×218 | |
| [x] | `images/constructions/rassor.png` (no mapa) | miner_robot, painel | 264×191 | |
| [ ] | `images/constructions/miner_robot.png` (só HUD) | main_level | 410×199 | |
| [x] | `images/constructions/repair_robot.png` | repair_robot, painel | 474×461 | |
| [x] | `images/constructions/synthesizer.png` | synthesizer, painel | 500×500 | |
| [x] | `images/constructions/water_condenser.png` | painel | 621×402 | sim (hoje achatado) |
| [x] | `sprites/repair_robot/repair_robot_1..4.png` | repair_robot | 474×461 | |
| [ ] | `sprites/water_condenser/water_condenser_1..4.png` | water_condenser | 621×402 | sim |
| [x] | `sprites/space_shuttle.png` (nave no mapa) | space_shuttle | 377×661 | |
| [ ] | `images/test/astronaut.png` (jogador, provisório) | player | 351×351 | sim |

### Ícones
| ✓ | Arquivo | Usado em | Hoje (px) |
|---|---|---|---|
| [x] | `icons/resources/` energy, hydrogen, metal, organics, oxygen_tank, water | HUD, sintetizador, slots | 512×512 |
| [x] | `icons/status/` satiety, hydration, rest, sanity, oxygen_tank | HUD | 512×512 |
| [x] | `icons/studies/` botany, electronics, metallurgy | HUD, estudos | ~450×400 |
| [x] | `icons/studies/` book, clock | HUD | 512×512 |
| [x] | `icons/tools/hammer.png` | HUD | 512×512 |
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
| [x] | `backgrounds/space_background.png` | menu principal | 1312×887 |
| [x] | `backgrounds/space_shuttle.png` | interior da nave | 500×500 |
| — | ~~`images/objects/*`~~ (8) | dispensado: áreas clicáveis no fundo do interior | apagados |
| [x] | `cockpit/cockpit.png` | cockpit | 955×607 |
| [x] | `radar/radar.png` | radar | 1920×1080 (era 711×715; cena em escala 0,6) |
| [x] | `backgrounds/mars_i.jpeg`, `mars_ii.jpeg` | tela de carregamento | 292×180, 330×163 |

### Não gerar com IA
- **Bandeiras** (`icons/languages/`): a IA erra os detalhes. Usar um pacote de bandeiras de domínio público ou licença livre (ex.: *flag-icons*, MIT) no mesmo tamanho.
- **Logo** `images/introduction/veggi3_logo.png`: é a sua marca; manter.
- **Modelos 3D** (`models/`) e quadros da tela de carregamento (`models/loading/`): fora deste escopo.

### Sem uso (apagados em 2026-12-03; recuperáveis pelo git)
`icons/mouse/*` (3), `images/backgrounds/cabin_space_shuttle.png`, `images/backgrounds/mars_desert.jpg`, `images/buttons/interact/base_button.png`, `images/ui/constructions/construction_icon_hover.png`, `sprites/repair_robot/repair_robot_5.png`, `videos/*.mp4`.

### Faltando (o jogo não tem) — prompts em [[Prompts de Arte]]
| ✓ | Arquivo | Prompt | Precisa de código |
|---|---|---|---|
| [x] | `images/backgrounds/mars_ground.png` | Chão de Marte | feito: `MarsGround` no `main_level`, repetido, escala 0,5 |
| ½ | `sprites/player/idle_*`, `walk_*` (5 de 15; ver lote 1) | Jogador (Barry) | sim (animações) |
| [x] | `images/constructions/broken/*` (6 de 6) | Construção quebrada | feito: `ConstructionData.broken_texture` |
| [x] | `icons/events/*` (4 de 4) | Ícones | feito: `GameEventData.icon` no aviso do HUD |
| [x] | `icons/tools/repair_robot.png` | Ícones | feito: linha de robôs |

> [!info] Cutscenes
> As 13 ilustrações de abertura, decolagem e finais têm encomenda própria: [[Briefing de Cutscenes]].

## 6. Licença
Antes de publicar ou vender, conferir os termos de uso do Gemini para imagens geradas e guardar os prompts usados (esta nota já serve de registro).
