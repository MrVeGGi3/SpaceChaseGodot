---
tags: [qa, ui, revisão]
data: 2026-12-07
status: aberta
commits: 6b37e22, e741913, 4b37b7e
---

# Revisão 2026-12-07 — HUD e arte nova

Escopo: HUD depois dos lotes de arte 2 (ícones, nave, radar), sprites de construção quebrada, ícones nos avisos de imprevisto e na linha de robôs. Ver [[Guia de Arte]] e [[Interfaces]].

> [!success] Resumo
> Testes 132/132. 12 estados capturados (mapa, 4 imprevistos + sem energia em pt_BR/ru/es/cmn, 6 quebradas, radar novo × antigo, janela 1024×677). Nenhum `SCRIPT ERROR`. O que mudou hoje funciona; os problemas são de leitura e alguns antigos que ficaram mais visíveis.

![[mapa_normal.jpg|700]]

## Achados

### 1. Condensador pronto aparece como laje e quebrado vira outro objeto — média/alta
- [x] Corrigido *(2026-12-08: a cena passou a usar só a animação "Constructed" com a arte nova `images/constructions/water_condenser.png`, escala uniforme 0,364 e sem `autoplay`, como o painel solar. Os quadros antigos 1..4 (foto) saíram da cena. O `build_stage_sprite` não foi ligado: os quadros de obra novos ainda não foram gerados (ver [[Prompts de Arte]]); ligar quando chegarem. Colisão (~237×145) ficou maior que o desenho; rever junto.)*
- **Onde:** `entities/constructions/water_condenser.tscn` (nó `AnimatedSprite2D`, `autoplay = "1"`); o nó raiz não liga `build_stage_sprite`, então `Construction._update_visuals` não troca a animação.
- **O que acontece:** pronto fica no quadro "1" (laje cinza, arte antiga); quebrado aparece o desenho novo, mais estreito e alto; consertado volta a laje. Bug antigo; o sprite de quebrada deixou o contraste gritante.
- **Correção:** ligar `build_stage_sprite = NodePath("AnimatedSprite2D")` no `WaterCondenser` e tirar o `autoplay`; atualizar o comentário "Só o robô de conserto" em `construction.gd`. Revisar a escala 0,5 × 0,364 quando chegarem os quadros novos.

![[condensador_intacto_x_quebrado.jpg|700]]
![[construcoes_intactas_x_quebradas.jpg|700]]

### 2. Avisos de imprevisto com pouco contraste e por cima da nave — média
- [x] Corrigido *(2026-12-08: `EventLabel` com `StyleBoxFlat` preto 55 %, cantos 6, margem 8/4; alinhado à esquerda; `offset_right` 790. Com 5 avisos o bloco vai até y≈355 sem tocar a nave; cobre o jogador se ele estiver logo abaixo do HUD — aceitável, rever se incomodar.)*
- **Onde:** `levels/main_level.tscn` → `StatusHUD/EventLabel`; `ui/hud/status_hud.gd` (`_update_warnings`).
- **O que acontece:** texto laranja-claro sobre chão laranja (~2,4:1, só lê pelo contorno); ícones da tempestade e do apagão somem no chão; com 5 linhas o bloco desce até y≈255 e passa por cima da nave; centralizado, os ícones ficam em zigue-zague. Quebra de linha ok em todos os idiomas (pt/ru deixam uma palavra sozinha na linha da recicladora); CJK ok.
- **Correção:** `StyleBoxFlat` de fundo (preto 55%, cantos 6, margem 8/4); alinhar à esquerda; `offset_right` ≈ 790.

![[avisos_fundo_escuro.jpg|700]]
![[avisos_pt_BR.jpg|700]]
![[avisos_zoom.jpg|700]]
![[avisos_ru.jpg|700]]
![[avisos_es_1024x677.jpg|700]]
![[avisos_cmn.jpg|700]]

### 3. Linha de robôs sem contorno, descentralizada, botões −/+ minúsculos — média
- [x] Corrigido *(2026-12-08: rótulo com contorno preto de 4 px; −/+ 28×28 com fonte 20; ícone 28 px (`ROBOT_ROW_ICON_SIZE`); `_center_robot_row()` faz `reset_size()` e centraliza sob o botão a cada atualização. Teste `test_robot_row_is_centered_under_build_button`.)*
- **Onde:** `entities/constructions/construction.gd` (`_build_robot_row`, `_update_robot_row`).
- **O que acontece:** rótulo branco sem contorno some sobre a armação branca; a linha cresce para a direita e passa 50–80 px do botão Fix (pior em ru); − e + quase invisíveis; ícone de 22 px pequeno.
- **Correção:** contorno preto de 4 px no rótulo; centralizar sob o botão depois de mudar o texto (`reset_size()` + ajuste de `position.x`); −/+ com `custom_minimum_size` 28×28; ícone 28 px.

![[linha_robos_centrada_ru.jpg|700]]
![[linha_robos_a.jpg|700]]
![[linha_robos_b.jpg|700]]

### 4. Botão "Fix"/"Construct" fixo em inglês — média
- [x] Corrigido *(2026-12-09: chaves `CONS_BUILD`/`CONS_FIX` nos 5 idiomas; `construction.gd` põe a chave no `build_button` (tradução automática do Button) e as 6 cenas usam `CONS_BUILD`. Teste `test_build_button_uses_translation_keys`; `test_scene_keys_exist_and_auto_translate` cobre as cenas.)*
- **Onde:** `construction.gd` (`build_button.text = "Fix"/"Construct"`) e o `text` das cenas de construção (`repair_robot.tscn` tem "Construir").
- **Correção:** chaves `CONS_FIX` e `CONS_BUILD` nos 5 idiomas, `tr()` no código e a chave no `text` das cenas.

![[quebradas_ru.jpg|700]]

### 5. Botão Fix cobre o desenho de quebrada — baixa/média
- [x] Corrigido *(2026-12-09: `Construction._place_build_button()` põe o botão centrado na base dos pixels opacos do desenho (sobe só `BUILD_BUTTON_OVERLAP` = 12 px), e a linha de robôs vem abaixo. A posição do botão nas cenas deixou de valer. Teste `test_build_button_sits_at_art_base`.)*

![[botao_na_base_ru.jpg|700]]
- **O que acontece:** justamente com o jogador perto, a fumaça e as rachaduras ficam atrás do botão.
- **Correção:** descer o `build_button` para a base do sprite em cada cena, ou fundo do botão mais transparente.

### 6. Rótulos do HUD errados ou cortados — média
- [x] Corrigido *(2026-12-09: ru com `BUILD_BUTTON` = "Строить" e `STUDIES_BUTTON` = "Исследования"; espaços e tabs tirados de todas as células do CSV; "Escala de Tempo: 1 x". O rótulo do HUD ganhou chave própria `HUD_BUILD` ("Obras" em pt/es, decisão do usuário: "Construir" em fonte 30 não cabe); o botão do painel continua com `BUILD_BUTTON` = "Construir". O "Construído" fixo em `build_buttons.gd` virou a chave `CONS_BUILT`. Testes `test_csv_cells_have_no_surrounding_whitespace` e `test_hud_labels_in_russian`. "ESTUDIOS" (es) passa um pouco da borda do quadro, mas é legível.)*

![[hud_obras_pt_es.jpg|700]]
![[hud_ru.jpg|700]]
- **Onde:** `localization/space_chase.csv`; `ui/hud/status_hud.gd` (escala de tempo).
- **O que acontece:** em ru `BUILD_BUTTON` = "Назад" (Voltar) e `STUDIES_BUTTON` = "Строить" (trocados); em pt/es "CONST" parece cortado; espaços/tabs no começo de valores (es, cmn, ru); "Escala de Tempo1 x" sem ": ".
- **Correção:** corrigir as células e tirar os espaços; "CONSTRUIR" com o rótulo mais largo ou fonte 26; `tr("TIME_SCALE") + ": " + ...`.

### 7. Radar: tela lavada e lista sobreposta — média
- [x] Corrigido *(2026-12-09: `DirectionalLight2D` e o clarão das animações removidos; abrir pela cabine chama `open()`, que toca o zoom. Lista e VOLTAR em tamanho real (sem escala), dentro do círculo e fora da barra de recursos; painel cinza removido. Nome comprido quebra linha: em ru o "(гипердвигатель)" fica em cima da marca ciano da arte, mas legível. Testes `test_radar_list_fits_in_circle` (5 idiomas) e `test_esc_closes_radar_while_opening`.)*

![[radar_lista_no_circulo.jpg|700]]
- **Onde:** `levels/radar_conditions_list.gd` (`_play_radar_animation` nunca é chamada; `DirectionalLight2D` fica em 1.0).
- **O que acontece:** a luz aditiva clareia tudo, inclusive o HUD; VOLTAR cobre "ROBÔS DE CONSERTO 0/10"; "Depositar" sai do círculo. Antigo (igual com o radar antigo). A arte nova encaixa.
- **Correção:** tocar a animação ao abrir (ou `energy = 0` no RESET); descer `CloseRadar` (`offset_top` ≈ 470); reduzir a escala do `TakeOffChecklist` para caber no círculo.

![[radar_novo.jpg|700]]
![[radar_antigo.jpg|700]]

### 8. Arte — baixa
- [x] Nave no mapa: chão com borda amarelo-esverdeada (parece grama); ~665 px de altura numa tela de 648, nariz atrás do painel ESTUDOS. *(2026-12-09: chão recolorido para terra de Marte; nave em escala 0,95 na posição (948, 382), inteira abaixo do HUD.)*
- [x] Estufa quebrada com verde chapado no vidro; fumaça verde no rassor e no sintetizador (sobra do chroma key). *(2026-12-09: verde trocado por cinza-azulado nos PNGs de hydroponics, rassor, synthesizer e solar_panel.)*
- [x] `events/power_outage.png` fraco em tamanho pequeno. *(2026-12-09: redesenhado em SVG, raio amarelo riscado de vermelho.)*
- [x] `recycler_failure` sem ícone ("⚠" destoa): gerar `icons/events/recycler_failure.png`. *(2026-12-09: feito em SVG, gota rachada com setas, ligado no `recycler_failure.tres`.)*
- Demais ícones: RGBA, sem halo, coerentes e legíveis em 40 px.

![[arte_retocada_mapa.jpg|700]]
![[nave_mapa.jpg|500]]
![[verde_nas_quebradas.jpg|700]]
![[icones_40px_marte.jpg|700]]

### 9. Botão "Conversion" do sintetizador fixo em inglês — baixa
- [x] Corrigido *(2026-12-10: chave `CONS_CONVERT` nos 5 idiomas; em ru "Конверсия", porque "Преобразовать" estoura o botão. `test_scene_keys_exist_and_auto_translate` cobre.)*

![[botao_converter_idiomas.jpg|700]]
- **Onde:** `synthesizer.tscn` (`text = "Conversion"`). Achado ao corrigir o #4.
- **Correção:** chave nova nos 5 idiomas, como no #4.

### 10. Textos fixos em português no painel do sintetizador e na tela de carregamento — média
- [x] Corrigido *(2026-12-10: chaves `SYNTH_*`, `LOADING`, `DID_YOU_KNOW` e `CURIOSITY_*` nos 5 idiomas; títulos centralizados. Curiosidades corrigidas: Lua (Armstrong), Laika (primeira a orbitar, não a primeira no espaço) e radiação (Marte recebe, não emite); a do sono em pé foi reescrita. "Syntetizor" virou "Synthesizer" em inglês. Teste `test_synthesizer_and_loading_have_no_fixed_text`.)*

![[sintetizador_carregamento_traduzidos.jpg|700]]
- **Onde:** `ui/panels/synthesizer/synthesizer_panel.tscn` ("Sintetizador", "Confirmar", "Apagar", "Voltar" e a confirmação de apagar); `ui/menus/loading/loading_screen.gd` e `.tscn` (curiosidades, "Você Sabia?"). Achado ao corrigir o #9, só pelo código.
- **O que acontece:** quem joga em outro idioma vê esses textos em português. Uma curiosidade está errada: o primeiro a pisar na Lua foi Neil Armstrong (1969); Gagarin foi o primeiro no espaço (1961).
- **Correção:** chaves nos 5 idiomas, como no #4; corrigir a curiosidade.

### 11. Painel do sintetizador desorganizado — média
- [x] Corrigido *(2027-01-01: layout refeito com containers, uma linha por conversão (entrada → saída) com setas na mesma coluna, fundo opaco e tudo entre as barras do HUD; campos calculados em verde e só leitura. Seta em `assets/icons/ui/arrow_right.svg`. Teste `test_synthesizer_panel_fits_between_huds` (5 idiomas). No caminho apareceu o [[Bugs Conhecidos#B35]], corrigido à parte.)*

![[sintetizador_linhas.jpg|700]]
- **Onde:** `ui/panels/synthesizer/synthesizer_panel.tscn`. Achado nas capturas do #10.
- **O que acontece:** as 3 conversões não têm seta nem alinhamento (não dá para saber o que vira o quê); ícones passam por cima da barra de status; botões por cima da barra de recursos; o fundo translúcido deixa o mapa competir com o conteúdo.
- **Correção:** refazer o layout com uma linha por conversão (entrada → saída), fundo opaco e botões fora do HUD.

## Não verificado
- 1920×1080 real, ultrawide e 4:3 (a tela limitou a janela a 1224×677 / 1024×677; com `canvas_items` o HUD só escala).
- Troca de idioma com avisos na tela (pelo código, o `EventLabel` só remonta quando muda evento/energia).
- Colisão da nave nova contra o desenho; ESC no radar; hover dos botões do HUD.
- Fluxo real de jogo: quebras e imprevistos foram forçados por script.
