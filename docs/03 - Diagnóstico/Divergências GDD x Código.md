---
tags: [diagnostico, gdd, balanceamento]
---

# Divergências GDD x Código

Onde o GDD e o código discordam. Cada linha precisa de uma **decisão**: alinhar o código ao GDD, ou atualizar o GDD.

| Tema | GDD | Código | Decisão |
|---|---|---|---|
| Condição de vitória — combustível | 5000 L de H₂ | `fuel >= 2000` (sem fonte) | ✅ GDD: depositar 5000 L de H₂ na cabine; `fuel` removido |
| Condição de vitória — robôs | 10 robôs de conserto | `== max_fix_robots` (5) | ✅ GDD: 10 robôs prontos; limite de construção = 10 |
| Condição de vitória — bico (100 kg) e reator (3500 kg) | exigidos | inexistentes | ✅ GDD: metal depositado no radar da cabine |
| Boost dos robôs | reduz tempo 5×–10× | `1 + 5 × robôs` (até 26×) | ✅ Novo valor: cada robô designado = 1× (9 robôs + jogador = 10×); livres não ajudam |
| Robôs constroem sozinhos | "constrói de forma automática" | só multiplica o trabalho do jogador | ✅ GDD: jogador designa robôs para obras novas e consertos; trabalham sem ele ([[Construções#Robô de Conserto / Manutenção]]) |
| Custo da Hidropônica | 20 kg | 10 kg | ✅ GDD: 20 kg |
| Tempo do Condensador | 7200 s (5 dias) | 3200 s | ✅ GDD: 7200 → 🤖 Fase 4: 1440 |
| Consumo do Condensador | 0,1 A/h | nenhum | ✅ GDD: 0,1 A/h; sem energia, para |
| Sintetizador — custo/tempo | 150 kg / 10080 s | 0 / 0 | ✅ GDD (manutenção 20000 / conserto 500, igual ao minerador) → 🤖 Fase 4: obra 2880 |
| H₂ → Energia | 64,6 A/h por L | 64,75 | ✅ GDD: 64,6 → 🤖 Fase 4: 2 A/h (eletrólise 3 A/h; o loop não pode gerar energia) |
| Eletrônica | só robôs | todas as construções exceto robô de conserto | ✅ GDD: só robôs (conserto e mineração), mínimo de 25% do tempo base |
| Estudos — nível 5 | existe | não existe | ✅ GDD |
| Estudos — XP por nível | 1440/2000/2100/2300/2500 | sempre 1440 (bug) | ✅ GDD |
| Metalurgia LVL4 | 11–13 kg | 11–14 kg | ✅ GDD |
| Botânica LVL3 | 7–9 kg | 8–10 kg | ✅ GDD |
| Botânica — efeito | "aumenta geração" | aumenta só o teto acumulado | ✅ GDD: produção sobe na proporção do teto ([[Estudos#Decisões]]) |
| Morte por fome | "7 dias" = 8040 s ⚠️ (7 dias = 10080) | 8040 | ✅ Texto do GDD: 10080 (7 dias) |
| Morte por O₂ | "10 min" = 10 s | 10 s | ✅ 10 min de jogo |
| Loucura | condição de morte | contagem nunca roda | ✅ GDD: contagem de 10080 min ativa |
| Dificuldade | 4 modos | nenhum | ✅ GDD: 4 perfis `DifficultyProfile` (valores iniciais em [[Dificuldade]]) |
| Imprevistos | por modo | só desgaste por tempo | ✅ GDD: `EventDirector` com 4 eventos por gravidade ([[Dificuldade#Imprevistos]]) |
| Recursos | 6 | 7 (`fuel`) | ✅ GDD: 6 recursos |
| Status — cores (comentário) | verde/amarelo/vermelho/preto | sem cor | ✅ GDD: item do HUD na Fase 3 |
| Morte — tempos (comentário em `StatusControl.gd`) | sede 3d, fome 7d, O₂ 5 min, loucura 14d, sono 10d | valores diferentes em `main_level.gd` | ✅ Código: sono 480, loucura 10080 (comentário antigo descartado) |

| Fonte de O₂ | eletrólise | eletrólise (inviável: ~28 mil A/h por dia) | 🤖 Fase 4: hidropônica libera O₂ (0,1 L/min) |
| Custo do Robô de Mineração | 100 kg | 100 kg | 🤖 Fase 4: 50 kg (sem minerador e com pouco metal, a partida travava) |
| Tempos de obra (robôs, sintetizador) | 5–7 dias | 5–7 dias | 🤖 Fase 4: 1–2 dias (10 robôs somavam 50 dias de obra; meta é vencer o Moderado em ~30) |

> [!tip] Como usar
> Marque a decisão (`GDD` / `Código` / `Novo valor`) e registre o valor final em [[Tabela de Balanceamento]]. Decisões grandes viram um ADR (`99 - Templates/Template - ADR`).
