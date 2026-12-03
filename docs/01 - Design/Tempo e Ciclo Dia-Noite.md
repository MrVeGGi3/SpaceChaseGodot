---
tags: [design, tempo]
codigo: res://autoload/time_manager.gd, res://ui/hud/status_hud.gd
---

# Tempo e Ciclo Dia-Noite

## Escala
**1 segundo real = 1 minuto de jogo** (`GameManager.minutes += delta`). Todas as taxas "por minuto" do código são, na prática, "por segundo real × time scale".

| Tempo de jogo | Segundos reais (1×) |
|---|---|
| 1 hora | 60 |
| 1 dia | 1440 |
| 5 dias | 7200 |
| 7 dias | 10080 |

## Calendário
Começa em **01/01, 06:00**. Mês vira quando `day == 30` → meses de **29 dias** (provável off-by-one).

## Controle de tempo (HUD)
| Botão | Efeito |
|---|---|
| ▶ Play | `Engine.time_scale = 1`, despausa a árvore |
| ⏸ Pause | `Engine.time_scale = 0`, pausa a árvore |
| ⏩ Acelerar | `Engine.time_scale += 0.5` (sem limite máximo) |

> [!warning] `Engine.time_scale` acelera tudo
> Animações, áudio com tween, timers de UI e a física também aceleram. No refactor, preferir um `TimeManager` com seu próprio multiplicador aplicado só à simulação. Ver [[Arquitetura Alvo]].

> [!bug] Sono avança só 1 hora
> Dormir soma centenas de minutos em `GameManager.minutes`, mas o `_process` converte no máximo 60 min → 1 h por frame e **zera** os minutos. Resultado: dormir 800 min avança 1 hora. Ver [[Bugs Conhecidos#B07]].

## Dia e noite
Usado pelo **Painel Solar** (produz das 06h às 18h) e pela **energia da nave** (gasta das 18h às 6h; sem energia, a sanidade cai 2×). Não há mudança visual de iluminação.

Relacionado: [[Status do Jogador]], [[Dificuldade]].
