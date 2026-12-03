---
tags: [balanceamento, referencia]
---

# Tabela de Balanceamento

Unidade de tempo: **minutos de jogo** (= segundos reais a 1×). Coluna **Final** fica vazia até a decisão em [[Divergências GDD x Código]]; depois deve espelhar os `.tres` ([[ADR-001 Dados de balanceamento em Resources]]).

## Construções
| Construção | Campo | GDD | Código | Final |
|---|---|---|---|---|
| Robô de Conserto | custo (kg metal) | 100 | 100 | |
| | construção | 7200 | 7200 | 7200 − Eletrônica (mín. 1800) |
| | intervalo de manutenção | — | 8000 | |
| | tempo de conserto | — | 100 | |
| | máximo | 10 (vitória) | 5 | 10 |
| Robô de Mineração | custo | 100 | 100 | |
| | construção | 7200 | 7200 | |
| | manutenção / conserto | — | 20000 / 500 | |
| | produção (kg/min) | — | 0,15–1,66 aleatório | |
| | mín. coleta / máx. | — | 5 / 20 | |
| | máximo | — | 5 | |
| Painel Solar | custo | 22 | 22 | |
| | construção | 360 | 360 | |
| | manutenção / conserto | — | 10000 / 100 | |
| | produção (A/h por min) | — | 0,15 (06h–18h) | |
| | máximo | — | 5 | |
| Condensador de Água | custo | 20 | 20 | |
| | construção | 7200 | 7200 | 7200 (GDD) |
| | manutenção / conserto | — | 14000 / 100 | |
| | produção (L/min) | — | 0,007 | |
| | consumo energia | 0,1 A/h | 0,1 A/h por hora | 0,1 A/h por hora (GDD) |
| | mín. / máx. | — | 5 / 20 | |
| | máximo | 1 | 1 (não aplicado) | |
| Hidropônica | custo | 20 | 20 | 20 (GDD) |
| | construção | 60 | 60 | |
| | manutenção / conserto | — | 20000 / 20 | |
| | produção (kg/min) | — | 0,003 | |
| | mín. / máx. | — | 2 / 14 | |
| | máximo | — | 5 | |
| Sintetizador | custo | 150 | 0 | 150 |
| | construção | 10080 | 0 | 10080 |
| | manutenção / conserto | — | 0 / 0 | 20000 / 500 |

> [!question] Ritmo de produção — fica para a Fase 4 (decidido em 2026-12-03)
> Hidropônica: 0,003 kg/min → **2 kg leva ~11h** de jogo; comer gasta 0,5 kg a cada ~4h. Minerador: até 1,66 kg/min → 20 kg em 12 min. A diferença de ordem de grandeza entre os dois parece não intencional.

## Status do jogador
| Status | Perda/min | Recuperação por ação | Limite em 0 (min) |
|---|---|---|---|
| Fome | 0,2 | +50 (−0,5 kg orgânicos) | 10080 (7 dias) |
| Sede | 0,4 | +50 (−1 L água) | 4320 |
| Fadiga | 0,06 | → 100 (dorme `(100−v)×16` min) | 480 |
| Loucura | 0,01 | +20 (música) | 10080 (inativo) |
| O₂ (fora) | 0,27 | — | 10 |
| O₂ (dentro) | +5,0/min; nave gasta 0,1 L/min (+5 L/min enquanto recarrega) | | |

## Energia da nave
`data/balance/vitals.tres` (grupo *Energia da nave*); gastos × `resource_use` da dificuldade.

| Gasto | Valor | Sem energia |
|---|---|---|
| Noite (18h–6h, aquecimento e luzes) | 0,05 A/h por min (36 por noite) | sanidade cai 2× até amanhecer (acordado) |
| Dormir | 0,01 A/h por min dormido (até 16 por sono completo) | descanso só até 50 |
| Condensador | 0,1 A/h por hora (2,4 por dia) | para de produzir |

Referência: 1 painel solar gera ~108 A/h por dia; a partida começa com 20 (× dificuldade).

## Recursos iniciais
| Água | O₂ | H₂ | Energia | Metal | Orgânicos |
|---|---|---|---|---|---|
| 2800 L | 5000 L | 300 L | 20 A/h | 500 kg | 200 kg |

## Sintetizador
| Receita | Entrada | Saída |
|---|---|---|
| Combustão | 1 L H₂ | 64,6 A/h |
| Eletrólise | 1 L H₂O + 41,6 A/h | 1 L H₂ + 0,5 L O₂ |
| Síntese de água | 1 L H₂ + 0,5 L O₂ | 1 L H₂O |

## Estudos
| Nível | XP | Metalurgia (kg) | Botânica (kg) | Eletrônica (−min) |
|---|---|---|---|---|
| 1 | 1440 | 2–4 | 1–2 | 400 |
| 2 | 2000 | 5–7 | 3–5 | 800 |
| 3 | 2100 | 8–10 | 7–9 | 1000 |
| 4 | 2300 | 11–13 | 11–13 | 1200 |
| 5 | 2500 | 14–18 | 15 | 1440 |

> [!note] Fase 1
> Tabela de estudos alinhada ao GDD. O bônus é sorteado **uma vez** ao subir de nível e salvo. Eletrônica vale só para robôs.

Foco: após 50 min com o painel aberto, XP ×2.

## Robôs
Velocidade de obra/conserto = jogador trabalhando (0 ou 1) + robôs designados (1 cada). Robôs livres não contam. 9 robôs + jogador = 10× (GDD: 5×–10×). *(antes: `1 + 5 × robôs_prontos`, até 51×)*

## Vitória
| Requisito | GDD | Código |
|---|---|---|
| Bico | 100 kg ferro | 100 kg metal depositados ✅ |
| Combustível | 5000 L H₂ | 5000 L H₂ depositados ✅ |
| Reator | 3500 kg metal | 3500 kg metal depositados ✅ |
| Robôs de conserto | 10 | 10 prontos ✅ |

## Dificuldade
Multiplicadores sobre todos os números acima (**Moderado = 1**). Espelha `data/difficulty/*.tres`; tabela completa e explicação em [[Dificuldade]].

| Campo | Relax | Moderado | Realístico | Interestelar |
|---|---|---|---|---|
| Perda de status | 0,6 | 1 | 1,5 | 2,5 |
| Perda do tanque de O₂ (fora) | 0,6 | 1 | 1,25 | 2 |
| Tempo até morrer | 1,5 | 1 | 0,75 | 0,4 |
| Recursos iniciais | 1,5 | 1 | 0,8 | 0,5 |
| Gasto de recursos | 0,75 | 1 | 1,25 | 1,5 |
| Tempo de conserto | 0,5 | 1 | 1,25 | 1,5 |
| Intervalo de manutenção | 1,5 | 1 | 0,8 | 0,6 |
| Imprevistos por dia | 0 | 0,3 | 0,6 | 1,2 |
| Gravidade máxima | 0 | 1 | 2 | 3 |

Eventos (`data/events/*.tres`): rajada 30 min / 50% / máx. 1 quebra; pane 6 h; tempestade 8 h / 25% por painel; vazamento até consertar (20 kg de metal, 1 h) / 2 L/min de O₂. Carência: 2 dias. Detalhes em [[Dificuldade#Imprevistos]].
