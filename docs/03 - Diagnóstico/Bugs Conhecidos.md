---
tags: [diagnostico, bugs]
levantado_em: 2026-12-02
commit: d5c822e
---

# Bugs Conhecidos

Levantados por leitura do código (não por execução). Caminhos relativos a `Space Chase 2.0/`. Linhas referem-se ao commit `d5c822e`.

> [!success] Fase 1 concluída (2026-12-02)
> ✅ = corrigido. Nenhum bug em aberto (2027-01-01).
> Também corrigido: `SpaceShuttle.gd` gerava erro quando um corpo que não é `CharacterBody2D` entrava na área da nave.

**Severidade:** 🔴 crítico (crash ou impede o jogo) · 🟠 alto (regra central errada) · 🟡 médio · ⚪ baixo

| ID | Sev. | Resumo | Onde | Fase |
|---|---|---|---|---|
| ✅ [[#B01]] | 🔴 | Ninguém morre: `GameOver()` vazio | `scripts/level/main_level.gd:187` | 1 |
| ✅ [[#B02]] | 🔴 | Vitória impossível: combustível não tem fonte | `scripts/check_box_win_condition.gd:21` | 1 |
| ✅ [[#B03]] | 🔴 | Coletar metal crasha (`GameManager.iron`) | `scripts/constructions/MinerRobot.gd:43` | 1 |
| ✅ [[#B04]] | 🔴 | Estudos: crash ao abrir no nível 4 | `scripts/studies/studies.gd:145` | 1 |
| ✅ [[#B05]] | 🔴 | Save duplica construções / corrompe dados | `Data/save.gd` | 1 |
| ✅ [[#B06]] | 🔴 | Save em `res://` não funciona em build | `Data/save.gd:24` | 1 |
| ✅ [[#B07]] | 🟠 | Dormir avança só 1 hora | `scripts/level/main_level.gd:70` | 1 |
| ✅ [[#B08]] | 🟠 | Status passam de 100 e ficam negativos | `scripts/characther/player.gd:50,101` | 1 |
| ✅ [[#B09]] | 🟠 | Flags de limite nunca resetam; sede liga loucura | `scripts/characther/player.gd:56` | 1 |
| ✅ [[#B10]] | 🟠 | Recursos ficam negativos; construção sem metal suficiente | `scripts/Global/GameManager.gd:109` | 1 |
| ✅ [[#B11]] | 🟠 | Limites de construção não são aplicados | `scripts/constructions/SpawnButton.gd` | 1 |
| ✅ [[#B12]] | 🟠 | Contagem de robôs prontos errada | `scripts/Global/GameManager.gd:89` | 1 |
| ✅ [[#B13]] | 🟠 | Estudos nunca aumentam o XP exigido | `scripts/studies/studies.gd:40` | 1 |
| ✅ [[#B14]] | 🟠 | Bônus de Eletrônica gera tempo negativo | `scripts/constructions/Constructions.gd:123` | 1 |
| ✅ [[#B15]] | 🟠 | ESC fecha janela **e** abre a pausa | `scripts/ui/pause_menu.gd:27` | 2 |
| ✅ [[#B16]] | 🟡 | Botão Pause do HUD é desfeito pelo menu de pausa | `scripts/ui/pause_menu.gd:31` | 2 |
| ✅ [[#B17]] | 🟠 | Sintetizador: sem checagem, fórmula O₂ errada, reset não zera | `scripts/constructions/Sintetizor.gd` | 1 |
| ✅ [[#B18]] | 🟠 | Sintetizador grátis e instantâneo | `scripts/constructions/SintetyzorCons.gd:8` | 1 |
| ✅ [[#B19]] | 🟡 | Bônus de estudo descartado no teto de coleta | `Hidroponics.gd:40`, `MinerRobot.gd:58` | 1 |
| ✅ [[#B20]] | 🟡 | Placement aceita sobreposição | `scripts/Global/InstantiateConstructionsManager.gd:67` | 1 |
| ✅ [[#B21]] | 🟡 | ESC não cancela placement em posição inválida | `InstantiateConstructionsManager.gd:44` | 2 |
| ✅ [[#B22]] | 🟡 | Energia nunca é consumida pelo tempo/sono | `scripts/level/main_level.gd:43` | 1 |
| ✅ [[#B23]] | ⚪ | ESC na tela de slots dispara no press e no release | `Data/save_screen.gd:42` | 2 |
| ✅ [[#B24]] | ⚪ | Aceleração de tempo sem limite | `scripts/ui/StatusControl.gd:96` | 2 |
| ✅ [[#B25]] | ⚪ | Meses de 29 dias | `scripts/level/main_level.gd:77` | 2 |
| ✅ [[#B26]] | ⚪ | Clique-para-andar usa coordenada de tela | `scripts/characther/player.gd:34` | 3 |
| ✅ [[#B27]] | 🔴 | Sintetizador com sinal do H₂ invertido (energia infinita) | `scripts/constructions/Sintetizor.gd:87` | 2 |
| ✅ [[#B28]] | 🔴 | Construção quebrada segue produzindo e o conserto nunca avança | `scripts/constructions/*.gd` (`simulate`) | 2 |
| ✅ [[#B30]] | 🔴 | Colocação sempre vermelha: a área contava o próprio corpo da construção | `entities/constructions/construction.gd` (`is_blocked`) | 2 |
| ✅ [[#B31]] | 🟠 | Botão Comer sem efeito (handler apagado no refactor do SurvivalSystem) | `levels/inside_space_shuttle.gd` | 2 |
| ✅ [[#B32]] | 🟠 | Barra de volume ia a +40 dB (0–100 tratado como 0–1) | `ui/panels/options/audio_control.gd` | 4 |
| ✅ [[#B33]] | 🔴 | O₂ infinito: tanque enchia dentro da nave com o estoque em 0 | `systems/survival_system.gd` | 4 |
| ✅ [[#B34]] | ⚪ | Sintetizador sem animação de cor da barra (erro a cada atualização da obra) | `entities/constructions/construction.gd` | 4 |
| ✅ [[#B35]] | 🔴 | Painel do sintetizador com taxas antigas (energia infinita) e entrada negativa devolvia recurso | `ui/panels/synthesizer/synthesizer_panel.gd` | 4 |
| ✅ [[#B36]] | 🟠 | Web: chinês vira quadradinhos em todas as telas | `assets/fonts/`, `project.godot` | 4 |
| ✅ [[#B37]] | 🟠 | Telas de slots abrem com dados de exemplo em vez dos saves | `slot_select_screen.gd`, `save_load_panel.gd` | 4 |
| ✅ [[#B38]] | 🟠 | "Continuar" em slot vazio abre partida com recursos em 0 | `slot_select_screen.gd` | 4 |
| ✅ [[#B39]] | 🟡 | Web: "Sair" congela o jogo na página | `ui/menus/main_menu/main_menu.gd` | 4 |
| ✅ [[#B40]] | 🟡 | Barra Música não muda nada e vários efeitos ignoram a barra Efeitos | cenas com `AudioStreamPlayer` | 4 |
| ✅ [[#B41]] | 🟡 | Cliques seguidos em "Ouvir música" tocam várias músicas juntas | `levels/inside_space_shuttle.gd` | 4 |
| ✅ [[#B42]] | ⚪ | Descrição do robô de conserto (e do minerador em russo) sai do card | `constructions_panel.tscn` | 4 |
| ✅ [[#B43]] | 🟠 | Web: ✔/✘ da decolagem e ● dos cards viram quadradinhos | `cockpit.gd`, `radar_conditions_list.gd`, `constructions_panel.gd` | 4 |
| ✅ [[#B44]] | 🟠 | Estudar não ocupava o Barry: andava e construía ao mesmo tempo | `player.gd`, `construction.gd`, `study_panel.gd` | 4 |
| ✅ [[#B45]] | 🟠 | Eletrônica usava a tabela antiga (até −1440 min) | `study_panel.gd` | 4 |
| ✅ [[#B46]] | 🟡 | Sintetizador aberto funcionava na pane, deixava andar e lia "1,5" como 1 | `synthesizer_panel.gd`, `player.gd` | 4 |
| ✅ [[#B47]] | 🔴 | Construir de dentro da nave deixava o Barry preso e invisível | `build_placer.gd`, `main_level.gd` | 4 |
| ✅ [[#B48]] | 🔴 | Rodar os testes apagava o save do slot 3 | `test_phase1_regression.gd`, `test_runner.gd` | 4 |
| ✅ [[#B49]] | 🟡 | "Robôs de Conserto" com o "ô" em outra fonte no radar | `radar_conditions_list.tscn` | 4 |
| ✅ [[#B29]] | 🟡 | ESC não faz nada em sub-painéis de estudo, sintetizador e janelas de confirmação | `pause_menu.gd` (`blocking_panels`) | 2 |

---

### B01
**Ninguém morre — `GameOver()` vazio** · 🔴
`main_level.gd:187` — `func GameOver(): pass`. As contagens de morte rodam, mas nada acontece. Além disso, `_crazyness_countdown_to_game_over` não existe (só fome, sede, sono e O₂ são verificados em `_process`, linhas 86–90).
**Correção:** emitir sinal `game_over(reason)`; tela de Game Over com causa da morte; implementar contagem de loucura.

### B02
**Vitória impossível** · 🔴
`check_box_win_condition.gd:21` exige `GameManager.fuel >= 2000`, mas nada produz `fuel`. `cockpit.gd:39` — `GameEnd()` só faz `print`. Ver [[Condições de Vitória e Derrota]].
**Correção:** usar H₂ (GDD: 5000 L), adicionar consertos de bico e reator, tela de final.

### B03
**Coletar metal crasha** · 🔴
`MinerRobot.gd:43` — `GameManager.iron += iron_earnt`. `iron` não existe no `GameManager` → erro em runtime.
**Correção:** `GameManager.metal += ...`.

### B04
**Estudos: crash no nível 4** · 🔴
`studies.gd:145` — `get_upgrade_level("Metal", actual_level + 1)`; os arrays têm índices 0–4. No nível 4, acessa `[5]`.
**Correção:** limitar `actual_level` ao máximo; adicionar nível 5 do GDD; dados em Resource ([[ADR-001 Dados de balanceamento em Resources]]).

### B05
**Save corrompe/duplica dados** · 🔴
Ver lista S1–S11 em [[Sistema de Save#Bugs do save (resumo)]]. O mais grave: arrays de construção acumulam entre saves da mesma sessão → construções duplicadas ao carregar.

### B06
**Save em `res://`** · 🔴
`save.gd:24-26`. Em build exportado `res://` é somente leitura; `FileAccess.open` retorna `null` → crash em `store_line`.
**Correção:** `user://saves/slot_N.json` ([[ADR-002 Save versionado em user]]).

### B07
**Dormir avança só 1 hora** · 🟠
`inside_space_shuttle.gd:68` soma `(100 − sleepy) × 16` minutos de uma vez. `main_level.gd:71-73`: `if minutes >= 60: hour += 1; minutes = 0` → converte só 1 hora e descarta o resto. O mesmo vale para dias (`hour == 24`).
**Correção:** `TimeManager.advance(minutes)` com divisão inteira (`hours = floor(min/60)`), e avançar também as simulações (construções, produção) pelo mesmo tempo.

### B08
**Status fora de 0–100** · 🟠
`player.gd:50-52` e `101-104` fazem `for value in [...]: value = 0` — isso altera a variável do laço, não o atributo. Comer 3× = fome 150.
**Correção:** `clampf` em setters (`var hungry: float: set(v): hungry = clampf(v, 0, 100)`).

### B09
**Flags de limite** · 🟠
`player.gd:56-66`: flags só viram `true`; os setters `_set_*_limit` nunca são chamados → após zerar uma vez, a contagem continua mesmo depois de comer. Linha 59-60: `if thirsty <= 0: is_crazyness_limit = true` (deveria ser `crazyness`). Linha 68: `limits` é uma cópia feita no `_ready`, então `critical_limit` nunca muda.
**Correção:** derivar o limite do valor (`is_depleted = value <= 0`), sem flags guardadas.

### B10
**Recursos negativos** · 🟠
`GameManager.gd:109-112` — mesmo problema de cópia de B08. `Constructions.gd:53` desconta metal sem verificar saldo; `SpawnButton` não checa custo.
**Correção:** `ResourceStore.try_spend(cost) -> bool`; desabilitar botão sem saldo.

### B11
**Limites de construção ignorados** · 🟠
- `InstantiateConstructionsManager._add_game_manager_number()` nunca é chamado → `hidroponics`, `miner_robots`, `solar_panel` ficam 0; `has_sint`/`has_water_cond` nunca viram `true` (exceto via load).
- `SpawnButton.gd:30-32`: o condensador é construído **mesmo** quando `has_water_cond` é `true`.
- Robôs: o limite compara com robôs **prontos**; dá para posicionar infinitos em obra.
**Correção:** contar instâncias existentes por tipo (`get_nodes_in_group` ou registro central) no momento do clique.

### B12
**Contagem de robôs prontos** · 🟠
`GameManager.gd:89-99`: para cada robô **não** pronto, subtrai 1 do total. 2 prontos + 1 em obra = 1. Também roda **todo frame**.
**Correção:** `robots.filter(func(r): return r.is_constructed).size()`, recalculado só quando um robô muda de estado (sinal).

### B13
**XP exigido não muda** · 🟠
`studies.gd:40-49` — `match actual_level:` com casos `"1"`, `"2"`… (String) contra `int`. Nenhum caso casa; `level_experience_upgrade` fica 1440.
**Correção:** tabela de XP por nível em Resource; índice inteiro.

### B14
**Eletrônica → tempo negativo** · 🟠
`Constructions.gd:123-124` subtrai `bonus_electronic_increase` (400–1200 s) de **todas** as construções, no `_ready`. Hidropônica (60 s) e Painel (360 s) ficam negativos → prontos instantaneamente. O Robô de Conserto (único que o GDD manda reduzir) **não** chama a função.
**Correção:** aplicar só a robôs, `maxf(min_time, base − bônus)`, e calcular dinamicamente (não no `_ready`).

### B15
**ESC disputado** · 🟠 ✅ *Fase 2 (`UIStack`; antes, remendo com `blocking_panels` na Fase 1)*
`pause_menu.gd:27-30` alterna `is_paused` em qualquer ESC. Ao mesmo tempo, `constructionsUI.gd:16-20`, `StudiesInterface.gd:12-17`, `radar_conditions_list.gd:13-18`, `GameSaveLoadScreen.gd:28-35` e o placement também tratam ESC. Fechar uma janela liga/desliga a pausa.
**Correção:** pilha de UI (`UIStack`): ESC fecha o topo; só abre pausa se a pilha estiver vazia. Consumir o evento com `get_viewport().set_input_as_handled()`.

### B16
**Pause do HUD desfeito** · 🟡
`pause_menu.gd:31-39` roda com `process_mode = ALWAYS` e, quando `is_paused == false`, força `get_tree().paused = false` todo frame. O botão ⏸ do HUD (`StatusControl.gd:89`) pausa a árvore, e no frame seguinte ela é despausada. Só o `time_scale = 0` segura o jogo.
**Correção:** um único dono do estado de pausa (`TimeManager`).

### B17
**Sintetizador** · 🟠
`Sintetizor.gd`:
- `85-90` converte sem verificar estoque.
- `67` água via O₂ = `oxygen / 2` (deveria ser `oxygen × 2`).
- `92-96` `reset_values()` itera sobre cópias — nada é zerado.
- `76-77` "Voltar" faz `hide()`, mas a flag `can_activate_sint_ui` continua `true` e `_process` reabre.
- `82-83` "Não" na confirmação de apagar fecha a UI inteira.

### B18
**Sintetizador grátis** · 🟠
`SintetyzorCons.gd:8-12` não chama `set_initial_status` → `metal_price = 0`, `time_to_construct = 0`, `manutence_time = 0` (quebra assim que fica pronto, a cada frame).
**Correção:** GDD: 150 kg, 10080 s.

### B19
**Teto descarta bônus** · 🟡
`Hidroponics.gd:40-41` / `MinerRobot.gd:58-59`: compara com `max + bônus`, mas atribui `max` → o excedente do bônus é perdido. Hidropônica: o bônus de Botânica aumenta só o teto, não a taxa (o GDD fala em "aumento de geração").

### B20
**Placement aceita sobreposição** · 🟡
`InstantiateConstructionsManager.gd:67` — `if bodies.size() == 0 or areas.size() == 0` → basta um dos dois vazio. Deveria ser `and`.

### B21
**ESC não cancela placement** · 🟡
`InstantiateConstructionsManager.gd:44` exige `can_put_here` para cancelar. Sobre posição inválida, não dá para cancelar.

### B22
**Energia não é consumida** · 🟡
`loss_energy_per_min` (`main_level.gd:43`) nunca é atribuído → 0. Dormir não gasta energia; o condensador não consome os 0,1 A/h do GDD. Energia só é gasta no sintetizador.
> ✅ Fase 3 (2026-12-03): condensador 0,1 A/h por hora; nave gasta 0,05/min à noite (sem energia, sanidade cai 2×); dormir gasta 0,01/min (sem energia, descanso só até 50).

### B23
**ESC no menu de slots** · ⚪
`save_screen.gd:42` — `event.is_pressed` sem parênteses (referência ao método, sempre verdadeira). Dispara também na soltura da tecla.

### B24
**Aceleração sem limite** · ⚪ ✅ *Fase 2 (TimeManager: 1×/2×/4×/8×)*
`StatusControl.gd:96` — `Engine.time_scale += 0.5` indefinidamente. Física e animações degeneram em escalas altas.
**Correção:** níveis fixos (1×, 2×, 4×, 8×).

### B25
**Meses de 29 dias** · ⚪
`main_level.gd:77` — `if day == 30` com dia começando em 1.

### B26
**Clique usa coordenada de tela** · ⚪ · ✅ Fase 4
`player.gd:34` usa `event.position` (viewport) como destino em coordenadas do mundo. Funciona só sem `Camera2D`/zoom. **Corrigido (2027-01-01):** `get_parent().make_input_local(event)` converte o clique para o espaço do mapa. Hoje o nível não tem câmera, então nada muda na tela; fica pronto para câmera e zoom. Teste `test_click_to_walk_follows_camera`.

### B27
**Sintetizador com sinal do H₂ invertido** · 🔴 ✅ *Fase 2 (ResourceStore.try_exchange)*
`Sintetizor.gd` — `hidrogen += h1 + h2 - h_conv`: combustão e síntese de água *geravam* H₂ (energia infinita) e a eletrólise o *consumia*. Corrigido para gastar entradas e somar saídas; coberto por `tests/test_resource_store.gd`.

### B28
**Construção quebrada produz e não conserta** · 🔴 ✅ *Fase 2 (Construction com `enum State`)*
Ao quebrar, `is_constructed` continuava `true`, então o ramo `elif is_constructed` sempre ganhava do `elif is_broken`: a máquina quebrada seguia produzindo e o progresso de conserto nunca avançava. Agora `BROKEN` não produz e `REPAIRING` avança com o boost; coberto por `tests/test_constructions.gd`.

### B29
**ESC morto em painéis e confirmações** · 🟡 ✅ *Fase 2 (`UIStack`)*
O remendo de [[#B15]] fazia a pausa ignorar o ESC com qualquer painel de `blocking_panels` aberto, mas botânica/mecânica/eletrônica e o sintetizador não tratavam ESC, então ele não fazia nada. Janelas (`Window`) de confirmação recebem o teclado e o ESC nunca chegava à raiz. Agora cada painel registra seu `close` no `UIStack` e as janelas repassam o ESC com `watch_window`; coberto por `tests/test_ui_stack.gd`.

### B30
**Nada pode ser construído** · 🔴 ✅ *Fase 2 (achado no roteiro A)*
A correção de [[#B20]] passou a bloquear qualquer sobreposição, mas a `Area2D` de cada construção tem máscara 5 e o `StaticBody2D` da mesma cena está na camada 4: a área sempre via o próprio corpo, então a colocação ficava vermelha em qualquer lugar. `is_blocked()` agora ignora os nós da própria construção. O teste antigo não pegou porque clicava antes de a física calcular as sobreposições; `tests/test_gameplay_buttons.gd` espera os frames de física e cobre os dois casos (livre e sobre outra construção).

### B31
**Botão Comer sem efeito** · 🟠 ✅ *Fase 2 (achado no roteiro A)*
`_on_eat_button_pressed` foi apagado no commit do `SurvivalSystem` (`dd0fe9f`); a cena seguia conectando o botão a um método inexistente. `tests/test_scene_connections.gd` agora confere todas as conexões de sinal das cenas.

### B32
**Volume estourado nas Opções** · 🟠 · ✅ Fase 4
As barras BGM/SFX vão de 0 a 100, mas o código convertia o valor direto com `linear_to_db` (que espera 0–1): mexer na barra levava o volume até +40 dB. Agora a barra é porcentagem e o `Settings` guarda 0–1.

### B33
**O₂ infinito** · 🔴 · ✅ Fase 4 (achado pelo bot de balanceamento)
Dentro da nave, o tanque do traje recarregava 5/min mesmo com o estoque de O₂ em 0 (o `ResourceStore` só travava o estoque em zero). Ninguém morria por falta de O₂. Agora a recarga usa só o que o estoque tem e, com a nave sem O₂, o tanque cai como lá fora.

### B34
**Sintetizador sem animação de cor** · ⚪ · ✅ Fase 4
A cena do sintetizador não tem `construction_progress_color` nem `maintenance_progress_color`; cada atualização da obra gerava `Animation not found`. `Construction` agora só toca a animação se ela existir.

### B35
**Energia infinita pelo painel do sintetizador** · 🔴 · ✅ Fase 4 (2027-01-01)
O balanceamento mudou as receitas em `data/synthesis/` (combustão 2 A/h, eletrólise 3 A/h), mas o painel usava constantes próprias (64,6 e 41,6): cada litro de água dava 23 A/h de lucro. O bot lê as receitas, por isso não pegou. Digitar um valor negativo também devolvia recurso. Agora o painel calcula tudo pelas receitas (`SynthesisRecipe`) e negativo vale 0.

### B36
**Chinês ilegível na Web** · 🟠 · ✅ Fase 4 (roteiro I, 2027-01-01)
Nenhuma fonte usada tem glifos chineses; no PC o Godot pega a do sistema, no navegador não há. As duas `noto_sans_sc_*.ttf` (28 MB) vão no pacote, mas nada as usa.
**Corrigido (2027-01-01):** o autoload `FontFallback` liga, só em chinês e russo, a fonte padrão e a Noto Sans SC como reserva de todas as fontes do jogo (nos outros idiomas mudaria a altura dos botões). A Noto variável (18 MB), sem uso, saiu do projeto. Fonte nova em cena ou tema: incluir em `GAME_FONTS`. Testes `test_every_font_covers_all_languages` e `test_scene_texts_have_glyphs`. Em russo, "Исследования" passa um pouco da borda do quadro do HUD.

### B37
**Slots com dados de exemplo** · 🟠 · ✅ Fase 4 (todas as plataformas)
`_show_data()` existe nas duas telas de slots, mas ninguém a chama: ao abrir aparece "Interstelar, 20-12-2024" nos três, com ou sem save. Na pausa o slot só atualiza depois de salvar ou carregar nele.
**Corrigido (2027-01-01):** as duas telas chamam `_show_data()` sempre que aparecem; slot vazio mostra a chave `SLOT_EMPTY` ("Vazio"), sem datas; o título da tela da pausa também virou chave. Teste `test_slot_screens_show_real_saves_when_opened`.

### B38
**Continuar em slot vazio** · 🟠 · ✅ Fase 4 (todas as plataformas)
`SaveSystem.load_slot` falha e avisa no console, mas o nível já abriu: partida com todos os recursos em 0.
**Corrigido (2027-01-01):** Continuar (menu) e Carregar (pausa, mesmo problema) desabilitam os slots sem save válido. Teste `test_empty_slots_cannot_be_loaded`.

### B39
**Sair congela na Web** · 🟡 · ✅ Fase 4
`get_tree().quit()` para o motor e a página fica com o último quadro, sem responder (e um erro de áudio no console).
**Corrigido (2027-01-01):** o menu esconde o botão Sair quando `OS.has_feature("web")`; no PC continua igual.

### B40
**Barras de volume sem efeito** · 🟡 · ✅ Fase 4 (todas as plataformas)
Nenhum som usava o barramento `BGM`: as 4 músicas do piano saíam em `SFX`. O som de trabalho do Barry, o áudio da intro e os botões do menu e das telas de slots não tinham barramento (`Master`) e ignoravam a barra Efeitos.
**Corrigido (2027-01-01):** piano em `BGM`, todo o resto em `SFX`. Teste `test_every_sound_follows_a_volume_bar`: som novo sem barramento faz a suíte falhar.

### B41
**Músicas sobrepostas** · 🟡 · ✅ Fase 4 (todas as plataformas)
Cada clique em "Ouvir música" sorteava e tocava uma música sem parar a anterior: com 5 cliques rápidos, 3 ou 4 tocavam juntas.
**Corrigido (2027-01-01):** a nova música interrompe a que estiver tocando. Teste `test_only_one_piano_music_plays_at_a_time`.

### B42
**Descrição cortada no painel de construções** · ⚪ · ✅ Fase 4 (todas as plataformas)
A descrição do robô de conserto não quebrava linha, passava da borda e sumia atrás do card vizinho. O mesmo no minerador, só em russo.
**Corrigido (2027-01-01):** as duas quebram linha dentro do card. De carona, erros de digitação nas opções: "Audio Setttings" e "TIpo de Tela", e a hidropônica em russo, que trazia o texto do condensador de água. Teste `test_construction_descriptions_fit_their_cards` (5 idiomas).

### B43
**Símbolos que nenhuma fonte tem** · 🟠 · ✅ Fase 4 (Web)
✔ e ✘ não existem em nenhuma fonte do jogo, e ● e ⚠ não existem na padrão. No PC o sistema completa; no navegador viram quadradinhos (mesma causa do [[#B36]]).
**Corrigido (2027-01-01):** ✔/✘ são desenhados (`ui/components/check_mark.gd`); ● virou • e ⚠ virou "!". A janela da decolagem ganhou ícone, explicação e barra por requisito (`requirement_row.gd`) e o atalho **Abrir radar**; o radar ganhou os ícones. Teste `test_symbols_in_code_exist_in_the_default_font`.

### B44
**Várias coisas ao mesmo tempo** · 🟠 · ✅ Fase 4
Com um estudo aberto, o clique direito ainda fazia o Barry andar e a obra dele continuava: estudar saía de graça, contra a decisão de 2026-12-03 ([[Estudos]]).
**Corrigido (2027-01-01):** uma coisa por vez. Estudando, ele não anda e a obra dele pausa (robôs seguem). Numa obra, fica até terminar ou apertar **Parar** (guarda o progresso). Começar outra obra ou entrar na nave para a atual. Dentro da nave, o clique direito não move mais o Barry lá fora. Testes em `test_gameplay_buttons.gd`.

### B45
**Eletrônica com a tabela antiga** · 🟠 · ✅ Fase 4
Quando as obras dos robôs passaram de 7200 para 1440 min, a Eletrônica foi escalada ×0,2 (80 a 288 min) em `data/studies/electronics.tres`, mas o painel não lia os `.tres`: tinha uma cópia com 400 a 1440. Já no nível 3 a obra batia no mínimo de 25%.
**Corrigido (2027-01-01):** `StudyPanel` lê XP, faixas e foco de `StudyData`. Ao carregar, o bônus de saves antigos volta para a faixa do nível. Teste `test_bonus_comes_from_the_data`.

### B46
**Sintetizador aberto ignorava o resto do jogo** · 🟡 · ✅ Fase 4
Com o painel aberto, uma pane elétrica ou quebra não impedia converter; o clique direito fazia o Barry andar; Obras e Estudos abriam por cima; e "1,5" com vírgula valia 1.
**Corrigido (2027-01-01):** o painel fecha quando a construção fica indisponível ou outro painel abre, e conta como "uma coisa por vez" ([[#B44]]). O campo aceita vírgula. Testes em `test_hud.gd` e `test_resource_store.gd`.

### B47
**Preso ao construir de dentro da nave** · 🔴 · ✅ Fase 4
Escolher uma construção no interior ou na cabine escondia essas telas, mas o Barry seguia "dentro": ele e a nave invisíveis e, desde [[#B44]], sem andar. Carregar um save feito dentro da nave abria o mapa com o mesmo estado errado.
**Corrigido (2027-01-01):** posicionar uma obra tira o Barry da nave, e o save feito dentro dela reabre no interior. Testes em `test_gameplay_buttons.gd`.

### B48
**Testes apagavam o slot 3 do jogador** · 🔴 · ✅ Fase 4
A suíte gravava e apagava o slot 3 na pasta real de saves (só na máquina de quem roda os testes; não afeta jogadores).
**Corrigido (2027-01-01):** cada processo de teste usa `user://test_saves_<n>`. Conferido com um save isca no slot 3, que sobreviveu à suíte completa.

### B49
**Acento fora da fonte no radar** · 🟡 · ✅ Fase 4
A lista do radar usava `digital_7.ttf`, que não tem nenhuma letra acentuada: o "ô" de "Robôs" vinha da fonte reserva.
**Corrigido (2027-01-01):** a lista passou para o painel **Preparar a decolagem**, com a fonte dos outros painéis. A digital ficou só no relógio, na data e em "Carregando".
