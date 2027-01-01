---
tags: [refactor, plano]
status: proposta
---

# Plano de Refactor

> [!abstract] Estratégia
> Refactor **incremental**, sempre com o jogo rodando ao fim de cada fase. Primeiro corrigir o que impede jogar, depois reorganizar a estrutura, depois adicionar o que falta do GDD. Cada fase fecha com um commit/PR e um teste manual (roteiro abaixo).

## Fase 0 — Preparação (½ dia)
- [x] Remover `space-chase-2.0-(4.4)/` do repositório (fica no histórico).
- [x] Remover `.rar` e `.png~`; `*~` e `*.rar` no `.gitignore`. (`Data/slot_*.json` mantidos por decisão; o jogo agora salva em `user://saves/`.)
- [x] Avaliar Git LFS para `mp4/fbx/glb/obj` — **não usar por enquanto** (arquivos já estão no histórico; LFS complica clone e CI). Rever se o repositório crescer. Os `.mp4` sem uso foram apagados.
- [x] Decidir [[ADR-003 Identificadores em inglês]] (afeta todas as fases seguintes) — inglês.
- [x] Preencher a coluna *Decisão* em [[Divergências GDD x Código]]. *(2026-12-03)*
- [x] ~~Instalar GUT ou gdUnit4~~ — substituído pela suíte própria (`tests/test_runner.gd`, `tools/run_tests.sh`).

## Fase 1 — Deixar o jogo jogável (bugs críticos)
Objetivo: dá para morrer, dá para vencer, save não corrompe. Sem mudanças grandes de arquitetura.
- [x] [[Bugs Conhecidos#B03]] metal do minerador
- [x] [[Bugs Conhecidos#B08]] clamp de status (setters)
- [x] [[Bugs Conhecidos#B09]] flags de limite → derivadas do valor
- [x] [[Bugs Conhecidos#B01]] Game Over com causa + contagem de loucura
- [x] [[Bugs Conhecidos#B02]] vitória: H₂, bico, reator, robôs; tela de final
- [x] [[Bugs Conhecidos#B07]] avanço de tempo correto ao dormir
- [x] [[Bugs Conhecidos#B10]] / [[Bugs Conhecidos#B11]] / [[Bugs Conhecidos#B12]] custo e limites de construção
- [x] [[Bugs Conhecidos#B13]] / [[Bugs Conhecidos#B04]] / [[Bugs Conhecidos#B14]] estudos
- [x] [[Bugs Conhecidos#B17]] / [[Bugs Conhecidos#B18]] sintetizador
- [x] [[Bugs Conhecidos#B05]] / [[Bugs Conhecidos#B06]] save (mínimo: limpar arrays, corrigir tipos, `user://`)

**Pronto quando:** roteiro de teste A passa.

> [!success] Concluída em 2026-12-02
> Teste automatizado de fumaça (headless) cobriu clamp, relógio, depósitos, contagens, estudos, save/load e Game Over/Vitória. Falta rodar os roteiros A e B manualmente no editor.

## Fase 2 — Fundações (arquitetura)
Objetivo: separar dados, regras e UI. Ver [[Arquitetura Alvo]].
1. [x] **Dados em Resources** — `ConstructionData`, `StudyData`, `SynthesisRecipe`, `BalanceConfig` ([[ADR-001 Dados de balanceamento em Resources]]).
2. [x] **TimeManager** (autoload) — relógio, velocidade (1×/2×/4×/8×), pausa, `advance(minutes)`, sinais `minute_passed`, `hour_changed`, `day_changed`. Remove `Engine.time_scale`.
3. [x] **ResourceStore** (autoload) — `get`, `add`, `try_spend(cost: Dictionary)`, sinal `changed(id, value)`.
4. [x] **Vitals** — status do jogador com clamp e sinais; `SurvivalSystem` aplica perdas e contagens de morte.
5. [x] **Construction** genérica com `enum State` e `ConstructionData`; produção via componente `Producer`.
6. [x] **SaveSystem** com `to_dict/from_dict` e versão ([[ADR-002 Save versionado em user]]).
7. [x] **UIStack** — ESC e pausa centralizados ([[Bugs Conhecidos#B15]], [[Bugs Conhecidos#B16]]).
8. [x] Localização por chave no nó; apagar `scripts/localization/*` ([[Localização]]).
9. [x] Renomeações ([[Convenções de Código]]) e nova estrutura de pastas.

**Ordem importa:** 1 → 2 → 3 → 4 → 5 → 6. O save deve ser reescrito **depois** que as entidades tiverem `to_dict`.
**Pronto quando:** roteiro A passa de novo + testes unitários de TimeManager, ResourceStore, Vitals e receitas do sintetizador.

> [!success] Itens 1–9 concluídos em 2026-12-03
> 70 testes headless passando (tempo, recursos, vitals, construções, save v1 + migração v0, UIStack, localização, conexões de sinal das cenas, botões de gameplay).
>
> **Roteiro A jogado em 2026-12-03:** achou [[Bugs Conhecidos#B30|B30]] (nada podia ser construído) e [[Bugs Conhecidos#B31|B31]] (botão Comer), ambos corrigidos. Construir, comer, salvar e carregar OK. Não exercitados nesta rodada: save com construção em obra e Game Over por O₂ (cobertos por testes).

## Fase 3 — Completar o GDD
- [x] [[Dificuldade]] — 4 perfis, seleção no novo jogo. *(multiplicadores aplicados; imprevistos e finais extras usam os campos nos itens seguintes)*
- [x] Imprevistos (`EventDirector`) — 4 eventos do GDD em `data/events/`, aviso no HUD, save. *(ver [[Dificuldade#Imprevistos]])*
- [x] Robôs de conserto trabalhando sozinhos — o jogador designa robôs por obra/conserto; 1× cada. *(ver [[Construções#Robô de Conserto / Manutenção]])*
- [x] Consumo de energia (condensador, noite, dormir). *(ver [[Tabela de Balanceamento#Energia da nave]])*
- [x] HUD com cores por faixa de status; cards de construção com status/% (fig. 2.7). *(ver [[Interfaces#Feito na Fase 3]])*
- [x] Feedback de decolagem (fig. 2.12) e finais. *(ver [[Condições de Vitória e Derrota#Decolagem (fig. 2.12, Fase 3)]] e [[Finais]])*

> [!success] Itens da Fase 3 implementados em 2026-12-03
> 118 testes headless passando. Falta jogar no editor os roteiros C a H e revisar os textos dos epílogos ([[Finais]]).

## Fase 4 — Polimento
- [ ] Arte e animações do personagem (README: "o que falta").
- [x] Balanceamento com planilha/simulação ([[Tabela de Balanceamento]]). *(bot em `tools/simulate.sh`; Moderado vence no dia ~28; achou [[Bugs Conhecidos#B33|B33]]/[[Bugs Conhecidos#B34|B34]]; perfil `medio` calibra a escada; minerador 50 kg; ver [[Tabela de Balanceamento#Simulação (Fase 4)]]; roteiro J)*
- [x] Persistir opções (volume, idioma, tela) em `user://settings.cfg`. *(autoload `Settings`; corrigiu [[Bugs Conhecidos#B32]])*
- [x] Exportação Web testada. *(presets Web/Linux/Windows em `export_presets.cfg`; exporta sem erro; Linux roda; Web testada em 2027-01-01 no Chromium e no Firefox 162: abre, joga, salva, e save/idioma/volume persistem ao recarregar e ao fechar o navegador; som medido na saída do Web Audio, igual nos dois; [[Bugs Conhecidos#B36|B36]]–[[Bugs Conhecidos#B42|B42]] corrigidos. O navegador só libera o som depois do primeiro clique, então a intro fica muda até lá. Falta ouvir: a medição não pega estalo nem atraso — roteiro I)*

---

## Roteiros de teste manual

### Roteiro A — sobrevivência básica
1. Novo jogo no slot 1.
2. Construir 1 hidropônica, 1 painel, 1 minerador; verificar metal descontado e bloqueio sem saldo.
3. Esperar produção; coletar orgânicos e metal (sem crash).
4. Entrar na nave; comer/beber até 100 (não passa de 100); dormir (relógio avança horas corretas).
5. Salvar; salvar de novo; carregar → mesmo número de construções, mesmos valores.
6. Ficar fora até zerar O₂ → Game Over com causa "oxigênio".

### Roteiro B — vitória (com cheat de recursos)
1. Dar recursos via console/debug.
2. Cumprir as 4 condições; checkboxes do radar marcam.
3. Decolar → tela de final.

### Roteiro C — dificuldade
1. Novo jogo em **Relax** no slot 1: metal inicial 750, O₂ 7500.
2. Novo jogo em **Interestelar** no slot 2: metal inicial 250, O₂ 2500.
3. Na tela de slots, cada slot mostra o nome traduzido da dificuldade; trocar o idioma e conferir.
4. Carregar um save antigo (sem dificuldade) → slot mostra **Moderado**.

### Roteiro D — imprevistos
1. Novo jogo em **Interestelar**, construir um painel solar e o sintetizador; acelerar o tempo (8×).
2. Esperar um aviso no HUD (≈1 por dia de jogo); conferir nome e descrição traduzidos.
3. Tempestade de areia: energia para de subir de dia; ao acabar, o aviso some e a produção volta.
4. Pane elétrica: o botão de abrir do sintetizador some; volta depois de 6 h.
5. Salvar com um evento ativo, carregar → o aviso volta e o efeito continua.
6. Vazamento de O₂: dentro da nave aparece **Consertar: Vazamento de O₂ (20 kg)**; sem metal fica desabilitado; consertar passa 1 h e o aviso some.
6b. Só em **Realístico**, a **Falha na recicladora** mostra **Consertar: Falha na recicladora (15 kg)**; a água cai devagar até consertar. Com ela e o vazamento juntos, o botão conserta um de cada vez.
7. Nos 2 primeiros dias de partida nenhum aviso aparece.
8. Novo jogo em **Relax**: vários dias sem nenhum aviso.

### Roteiro F — energia
1. Novo jogo, sem painel solar: anotar a energia às 18h e de novo às 6h (cai ~36).
2. Com a energia em 0 de noite, a sanidade cai visivelmente mais rápido; volta ao normal às 6h.
3. Dormir com energia: o descanso vai a 100 e a energia cai um pouco.
4. Dormir sem energia: o descanso para em 50.
5. Condensador pronto e sem energia: a água para de acumular.

### Roteiro G — HUD e cards
1. Deixar a sede cair: barra verde → amarela em 50 → vermelha abaixo de 25 → preta em 0, piscando com o tempo restante ao lado.
2. Beber: a barra volta à cor certa e o tempo some.
3. Noite sem energia: aparece "⚠ Sem energia…" e o número da energia fica vermelho; some às 6h.
4. Painel de construções com painéis prontos, um em obra e um quebrado: três linhas coloridas no card, a % da obra sobe com o painel aberto.
5. Conferir que o resumo não cobre a descrição nem o botão Construir (posição criada em código).

### Roteiro H — decolagem e finais
1. Cabine sem as metas → Decolar: janela "Ainda não dá para decolar" com ✘ e progresso; OK e ESC fecham.
2. Cumprir as metas (save com metal/H₂ e 10 robôs) → Decolar: 3-2-1 com a cabine tremendo, "Decolagem!", fade.
3. Epílogo: 3 telas com Continuar, depois resumo com dias, dificuldade, imprevistos e construções.
4. Repetir em **Realístico** (Volta para Casa) e **Interestelar** (A Pane).
5. Voltar ao menu: aparece "Finais: n/3" com os nomes; trocar o idioma e conferir.

### Roteiro I — builds
1. Exportar: `flatpak run org.godotengine.Godot --headless --path "Space Chase 2.0" --export-release Web ../builds/web/index.html` (idem `Linux`, `Windows`). Saída em `builds/` (fora do git).
2. Web local: `cd builds/web && python3 -m http.server 8000` e abrir `http://localhost:8000` no Firefox/Chrome. A build é *sem threads*: não precisa de cabeçalhos COOP/COEP (funciona no itch.io).
3. Conferir: intro, menu com Marte 3D, novo jogo, salvar e carregar (na Web o `user://` é o IndexedDB do navegador), opções mudam e persistem ao recarregar.
4. Windows: rodar `builds/windows/SpaceChase.exe` (o `.pck` fica ao lado).

### Roteiro J — ritmo (balanceamento)
1. Novo jogo em **Moderado**, jogar 2–3 dias de jogo a 8×: dá para construir painel, 2 estufas e um minerador no 1º dia?
2. O O₂ da nave sobe com 3+ estufas prontas (fotossíntese) e cai sem elas.
3. Dormir com descanso 0 leva ~8 h de jogo (antes ~27 h).
4. Comparar com o bot: `tools/simulate.sh moderate 3` (vence por volta do dia 28).

### Roteiro E — robôs de conserto
1. Construir 2 robôs de conserto (carregar um save com metal sobrando ajuda).
2. Colocar uma hidropônica e ficar perto: aparece `− Robôs: 0 (livres: 2) +`.
3. Apertar **+** duas vezes e sair de perto: a obra avança sozinha (voltar e ver a barra).
4. Ao terminar, os robôs voltam a ficar livres (`livres: 2`).
5. Com um robô designado, salvar e carregar: a designação continua.
6. Construção quebrada: designar um robô e conferir o conserto sem o jogador.
