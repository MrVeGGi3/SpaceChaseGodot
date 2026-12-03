---
tags: [design, gdd, status]
fonte: GDD cap. 2 — Mecânica
codigo: res://entities/player/vitals.gd, res://systems/survival_system.gd
---

# Status do Jogador

Cinco status, todos na escala **0–100** (100 = ótimo). Ficam em `Player` (`player.gd`).

| Status (GDD) | Variável no código | Recupera com (dentro da nave) | Consome |
|---|---|---|---|
| Fadiga | `sleepy` | Dormir (equipamento de dormir) | tempo de jogo, energia |
| Loucura | `crazyness` | Tocar instrumento (piano) | — |
| Fome | `hungry` | Comer | Orgânicos (0,5 kg) |
| Sede | `thirsty` | Beber | Água (1 L) |
| Oxigênio Respirável | `oxigen_tank` | Automático ao entrar na nave | O₂ da nave |

## Perda por minuto de jogo (código)
Definido em `main_level.gd` → `_set_loss_status_per_minute(0.2, 0.4, 0.01, 0.06)`:

| Status | Perda/min | De 100 a 0 em |
|---|---|---|
| Fome | 0,2 | 500 min (~8h de jogo) |
| Sede | 0,4 | 250 min (~4h) |
| Loucura | 0,01 | 10.000 min (~7 dias) |
| Fadiga | 0,06 | ~1.667 min (~28h) |
| Oxigênio (fora) | 0,27 | ~370 min |
| Oxigênio (dentro) | +5,0 | recupera em 20 min |

> [!warning] Fome e sede caem rápido demais vs. o GDD
> O GDD diz "7 dias sem comer" e "3 dias sem água" como **tempo de sobrevivência após zerar**. Com as taxas atuais, o jogador precisa comer a cada ~8h e beber a cada ~4h de jogo. Ver [[Tabela de Balanceamento]].

## Recuperação por ação (valores na cena `InsideSpaceShuttle.tscn`)
| Ação | Ganho | Custo |
|---|---|---|
| Comer | +50 fome | −0,5 kg orgânicos |
| Beber | +50 sede | −1 L água |
| Tocar música | +20 loucura | — (toca Mozart/Chopin/Liszt/Marriage aleatório) |
| Dormir | fadiga → 100 | avança `(100 − sleepy) × 5` minutos (Fase 4; antes ×16); fome/sede caem no período; gasta 0,01 A/h de energia por minuto dormido. **Sem energia** para o sono todo, o descanso só chega a 50 |

## Condições de morte (GDD)
Quando um status chega a **0**, inicia uma contagem. Se ficar em 0 por mais tempo que o limite, **Game Over**.

| Status | GDD (texto) | Segundos reais (GDD) | Valor no código |
|---|---|---|---|
| Fadiga | 8h sem dormir em fadiga máxima | 480 | 480 |
| Fome | 7 dias sem comer | 8040 ⚠️ (7 dias = 10080) | 10080 (decidido: vale o texto) |
| Sede | 3 dias sem água | 4320 | 4320 |
| Oxigênio | 10 min sem O₂ | 10 | 10 |
| Loucura | 1 semana em exaustão | 10080 | 10080 (contador **nunca é chamado**) |

> [!bug] Inconsistências
> - 7 dias = 10.080 min, não 8.040. Decidir qual é o correto.
> - "10 minutos = 10 segundos" quebra a escala de 1 s real = 1 min de jogo usada no resto.
> - `GameOver()` está vazio — ninguém morre. Ver [[Bugs Conhecidos#B01]].

## Feedback visual planejado (comentário em `StatusControl.gd`)
Barras em 4 cores (Fase 3, `ui/hud/status_hud.gd`):

| Cor | Faixa |
|---|---|
| Verde | acima de 50 |
| Amarelo | 25 a 50 |
| Vermelho | abaixo de 25 |
| Preto | em 0: a contagem até a morte está correndo. A barra pisca e mostra o tempo restante ao lado ("2d 14h", "5h 20min", "7 min") |

Relacionado: [[Condições de Vitória e Derrota]], [[Tempo e Ciclo Dia-Noite]].
