---
tags: [balanceamento, referencia]
---

# Tabela de Balanceamento

Unidade de tempo: **minutos de jogo** (= segundos reais a 1×). Coluna **Final** espelha os `.tres` ([[ADR-001 Dados de balanceamento em Resources]]); valores calibrados pelo bot na Fase 4 marcados com 🤖 (ver [[#Simulação (Fase 4)]]).

## Construções
| Construção | Campo | GDD | Código | Final |
|---|---|---|---|---|
| Robô de Conserto | custo (kg metal) | 100 | 100 | |
| | construção | 7200 | 7200 | 🤖 1440 − Eletrônica (mín. 360) |
| | intervalo de manutenção | — | 8000 | |
| | tempo de conserto | — | 100 | |
| | máximo | 10 (vitória) | 5 | 10 |
| Robô de Mineração | custo | 100 | 100 | 🤖 50 (evita a armadilha de metal) |
| | construção | 7200 | 7200 | 🤖 1440 − Eletrônica (mín. 360) |
| | manutenção / conserto | — | 20000 / 500 | |
| | produção (kg/min) | — | 0,15–1,66 aleatório | 🤖 0,05–0,15 aleatório |
| | mín. coleta / máx. | — | 5 / 20 | |
| | máximo | — | 5 | |
| Painel Solar | custo | 22 | 22 | |
| | construção | 360 | 360 | |
| | manutenção / conserto | — | 10000 / 100 | |
| | produção (A/h por min) | — | 0,15 (06h–18h) | 🤖 0,25 (180 por dia) |
| | máximo | — | 5 | |
| Condensador de Água | custo | 20 | 20 | |
| | construção | 7200 | 7200 | 🤖 1440 |
| | manutenção / conserto | — | 14000 / 100 | |
| | produção (L/min) | — | 0,007 | 🤖 0,08 (115 L/dia) |
| | consumo energia | 0,1 A/h | 0,1 A/h por hora | 0,1 A/h por hora (GDD) |
| | mín. / máx. | — | 5 / 20 | 5 / 🤖 60 |
| | máximo | 1 | 1 (não aplicado) | 1 |
| Hidropônica | custo | 20 | 20 | 20 (GDD) |
| | construção | 60 | 60 | |
| | manutenção / conserto | — | 20000 / 20 | |
| | produção (kg/min) | — | 0,003 | 0,003 |
| | O₂ liberado (L/min) | — | — | 🤖 0,1 (144 L/dia, direto no estoque) |
| | mín. / máx. | — | 2 / 14 | |
| | máximo | — | 5 | |
| Sintetizador | custo | 150 | 0 | 150 |
| | construção | 10080 | 0 | 🤖 2880 |
| | manutenção / conserto | — | 0 / 0 | 20000 / 500 |

> [!done] Ritmo de produção — calibrado na Fase 4 (antes: pergunta aberta)
> Hidropônica: 0,003 kg/min → **2 kg leva ~11h** de jogo; comer gasta 0,5 kg a cada ~4h. Minerador: até 1,66 kg/min → 20 kg em 12 min. A diferença de ordem de grandeza entre os dois parece não intencional.

## Status do jogador
| Status | Perda/min | Recuperação por ação | Limite em 0 (min) |
|---|---|---|---|
| Fome | 0,2 | +50 (−0,5 kg orgânicos) | 10080 (7 dias) |
| Sede | 0,4 | +50 (−1 L água) | 4320 |
| Fadiga | 0,06 | → 100 (dorme `(100−v)×5` min; 🤖 antes ×16) | 480 |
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
| Combustão | 1 L H₂ | 🤖 2 A/h (antes 64,6) |
| Eletrólise | 1 L H₂O + 🤖 3 A/h (antes 41,6) | 1 L H₂ + 0,5 L O₂ |

Combustão < eletrólise de propósito: o loop água → H₂ → energia sempre perde energia (testado em `test_data.gd`).
| Síntese de água | 1 L H₂ + 0,5 L O₂ | 1 L H₂O |

## Estudos
| Nível | XP | Metalurgia (kg) | Botânica (kg) | Eletrônica (−min) |
|---|---|---|---|---|
| 1 | 1440 | 2–4 | 1–2 | 🤖 80 |
| 2 | 2000 | 5–7 | 3–5 | 🤖 160 |
| 3 | 2100 | 8–10 | 7–9 | 🤖 200 |
| 4 | 2300 | 11–13 | 11–13 | 🤖 240 |
| 5 | 2500 | 14–18 | 15 | 🤖 288 |

Eletrônica escalada ×0,2 junto com a obra dos robôs (7200 → 1440): o efeito relativo é o mesmo de antes.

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

Eventos (`data/events/*.tres`): rajada 30 min / 50% / máx. 1 quebra; pane 6 h; tempestade 8 h / 25% por painel; vazamento até consertar (20 kg de metal, 1 h) / 🤖 1 L/min de O₂; recicladora (gravidade 2, **só Realístico**) até consertar (15 kg, 1h30) / 0,3 L/min de água. Carência: 2 dias. Detalhes em [[Dificuldade#Imprevistos]].

## Simulação (Fase 4)
`tools/simulate.sh [dificuldades] [sementes] [dias]` roda um bot que joga a partida real em headless (`tools/balance_bot.gd`) e imprime uma tabela por dificuldade com o resultado e os recursos nos dias 5, 10, 20, 30, 45, 60, 90 e 120.

**Estratégia do bot:** come/bebe/música abaixo de 50, dorme com descanso < 25, segue uma ordem fixa de obras (estufas extras se o O₂ ficar para < 4 dias), trabalha fora em blocos de até 4 h, designa todos os robôs livres, coleta tudo, faz eletrólise com a sobra, deposita metal (com 2 mineradores prontos) e H₂ na nave, conserta o vazamento na hora e guarda 20 kg de metal para isso no Interestelar. Não estuda.

**Perfis** (4º argumento): `perfeito` (acima) e `medio`, que imita um jogador comum: nota o vazamento 2–10 h depois, não guarda metal para ele, só reage ao O₂ acabando com 2 dias de folga, esquece robôs livres metade das vezes, fica à toa 1–3 h em 15% das decisões e cuida das necessidades só abaixo de 35. **A escada de dificuldade é calibrada contra o `medio`.**

**Meta (decidida em 2026-12-03):** Moderado vence em ~30 dias; escada de dificuldade (Relax e Moderado sempre, Realístico na maioria, Interestelar só às vezes).

| Dificuldade | Perfeito (20 sementes) | Médio (20 sementes) |
|---|---|---|
| Relax | 20/20, dia 24 | 20/20, dia ~25 |
| Moderado | 20/20, dia ~28 | 20/20, dia ~29,5 |
| Realístico | 20/20, dia ~40 (36–47) | 20/20, dia ~57 (40–79) |
| Interestelar | 20/20, dia ~50 | **4/20**, dia ~53; 16 mortes por O₂, dias 3–7 |

*(com a falha na recicladora, 2026-12-03)*

> [!warning] Achados do bot
> - **O₂ era infinito** (tanque enchia com o estoque em 0) → [[Bugs Conhecidos#B33]]. Corrigido, o consumo (~350 L/dia) não tinha reposição viável: a eletrólise pedia ~28 mil A/h por dia. Decisão: **hidropônica libera O₂** (fotossíntese).
> - **Armadilha de metal:** sem minerador e com menos metal que o custo dele, não há como ganhar metal. Decisão (2026-12-03): **minerador custa 50 kg**. O bot perfeito só cai nela com recursos iniciais ≤ 0,3 (antes: 0,45).
> - **Vazamento de O₂ 2 → 1 L/min:** com 2, o jogador médio perdia todas as partidas no Interestelar; com 1 vence 20%.
> - **Realístico não perde:** imprevistos de gravidade ≤ 2 não matam, e nem menos recursos (0,55), mais gasto (1,5), mais imprevistos (1,2/dia) ou liberar o vazamento fazem o jogador médio perder — a partida só fica mais longa (até ~45 dias). A diferença do Realístico é ritmo, não risco. *Testado:* a **falha na recicladora** (gravidade 2) não mata nem parando o condensador (o jogador médio conserta em até 10 h; a sede leva ~2 dias). Como a água vira o H₂ do combustível, ela **atrasa** a vitória. Decisão (2026-12-03): manter leve (0,3 L/min); o Realístico é a dificuldade **longa** (~57 dias para o jogador médio), sem derrota por sorte.
> - Com a recicladora o Interestelar ia a ~110 dias para o jogador médio. Decisão (2026-12-03): recicladora **só no Realístico**; o Interestelar volta a ~53 dias, com risco no começo.
