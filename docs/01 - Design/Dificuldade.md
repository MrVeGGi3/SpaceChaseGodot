---
tags: [design, gdd, dificuldade]
status: parcial (perfis e imprevistos prontos; finais extras pendentes)
codigo: res://data/difficulty/, res://data/difficulty_profile.gd, res://data/events/, res://systems/event_director.gd
---

# Níveis de Dificuldade

| Modo | Perda de status/recursos | Imprevistos | Outros | Final extra |
|---|---|---|---|---|
| **Relax** | baixa | nenhum | conserto mais rápido | — |
| **Moderado** | normal | alguns, fáceis | — | — |
| **Realístico** | "realista" para o tempo do jogo | mais frequentes, consequências brandas a graves | — | Final Verdadeiro |
| **Interestelar** | absurda | muitos e graves | poucos recursos; pequenos erros matam rápido | Final Bônus |

## Valores (Fase 3.1)
Multiplicadores sobre o balanceamento base ([[Status do Jogador]], [[Recursos]], [[Construções]]); **Moderado = 1** em tudo. Valores iniciais, para ajustar jogando.

| Campo | Relax | Moderado | Realístico | Interestelar | Onde age |
|---|---|---|---|---|---|
| `vitals_loss` | 0,6 | 1 | 1,5 | 2,5 | perda de fome, sede, sono, sanidade |
| `oxygen_tank_loss` | 0,6 | 1 | 1,25 | 2 | tanque de O₂ fora da nave |
| `death_minutes` | 1,5 | 1 | 0,75 | 0,4 | tempo com status zerado até morrer |
| `start_resources` | 1,5 | 1 | 0,8 | 0,5 | recursos do novo jogo |
| `resource_use` | 0,75 | 1 | 1,25 | 1,5 | O₂ da nave, comida e água das ações |
| `repair_minutes` | 0,5 | 1 | 1,25 | 1,5 | tempo de conserto |
| `maintenance_interval` | 1,5 | 1 | 0,8 | 0,6 | tempo até precisar de manutenção |
| `events_per_day` | 0 | 0,3 | 0,6 | 1,2 | imprevistos por dia de jogo ([[#Imprevistos]]) |
| `max_event_severity` | 0 | 1 | 2 | 3 | gravidade máxima |
| `extra_ending` | — | — | `true_ending` | `bonus_ending` | final extra (Fase 3.6) |

## Estado no código
- `DifficultyProfile` (`data/difficulty_profile.gd`) + `data/difficulty/{relax,moderate,realistic,interstellar}.tres`.
- `GameManager.difficulty` guarda o id (`String`, salvo em `meta.difficulty`); `difficulty_profile()` devolve o perfil. Vazio ou desconhecido (saves antigos) vira **Moderado**.
- Escolha na janela de confirmação do **Novo Jogo** (lista + descrição); o slot mostra o nome traduzido.
- Aplicado em `SurvivalSystem`, `Construction.repair_minutes()/maintenance_interval()` e nos recursos iniciais do `main_level`.
- Testes: `tests/test_difficulty.gd`.

## Imprevistos
Fase 3.2. **Carência:** nenhum imprevisto nos 2 primeiros dias de partida. Depois, o `EventDirector` (nó do nível) sorteia a cada tick com chance `events_per_day × minutos / 1440`; entre os eventos com gravidade ≤ `max_event_severity` que não estão acontecendo, escolhe um ao acaso. Vários eventos diferentes podem correr ao mesmo tempo; o mesmo evento não se repete enquanto dura.

| Evento | Gravidade | Duração | Efeito | Libera em |
|---|---|---|---|---|
| **Rajada de vento** | 1 | 30 min | 50% de chance por construção pronta de quebrar, no máximo 1 | Moderado+ |
| **Pane elétrica** | 1 | 6 h | sintetizador não abre | Moderado+ |
| **Tempestade de areia** | 2 | 8 h | painéis solares param; 25% de chance de cada um quebrar | Realístico+ |
| **Falha na recicladora** | 2 | até consertar | nave perde 0,3 L/min de água (× `resource_use`); botão na nave conserta com 15 kg de metal em 1h30. Não mata (o condensador dá água para beber): atrasa o combustível, que sai da água | só Realístico (`only_difficulties`) |
| **Vazamento de O₂** | 3 | até consertar | nave perde 1 L/min de O₂ (× `resource_use`; 🤖 Fase 4, era 2); botão **Consertar** na nave (o mesmo para todos os eventos com conserto, na ordem em que começaram) conserta com 20 kg de metal e 1 h | Interestelar |

- Dados em `data/events/*.tres` (`GameEventData`): alvos, chance e limite de quebras, `halts_targets`, `resource_drain`. Evento novo = um `.tres` + entrada no `CATALOG` do `EventDirector` + 2 chaves de tradução.
- Construção quebrada pelo evento vai para `BROKEN` (conserto normal). Parada (`Construction.halted`) não produz nem abre; o diretor reaplica a cada tick, então vale para construções colocadas ou carregadas durante o evento.
- Aviso no HUD (`EventLabel`): nome e descrição de cada evento ativo; some ao acabar.
- Save: `events.active` = `{id: minutos restantes}` e `events.elapsed_minutes` (carência; saves sem o campo contam como já passados).
- Eventos `until_repaired` (`GameEventData`): não acabam sozinhos; `EventDirector.repair(id)` gasta `repair_cost`, avança `repair_minutes` (o dreno continua durante o conserto) e encerra.
- Testes: `tests/test_events.gd`.

> [!success] Decidido em 2026-12-03
> - Vazamento de O₂ dura **até consertar** (GDD), pelo botão dentro da nave.
> - **2 dias de carência** no começo da partida.
