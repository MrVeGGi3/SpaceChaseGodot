---
tags: [design, gdd, construcoes]
codigo: res://entities/constructions/, res://autoload/construction_system.gd, res://data/constructions/
---

# Construções

Toda construção custa **Metal + Tempo Útil de Construção**. *Tempo útil* é o tempo em que o jogador interage, do lado de fora, com o objeto em construção; pode parar e retomar quando quiser.

## Catálogo

| Construção | Produz | Custo (GDD) | Tempo (GDD) | Limite | Script |
|---|---|---|---|---|---|
| Robô de Conserto | acelera construção/conserto | 100 kg | 1 dia (1440) — GDD: 5 dias | 5 (código) · 10 (vitória GDD) | `ConstructRobot.gd` |
| Robô de Mineração | Metal | 50 kg (GDD: 100) | 1 dia (1440) — GDD: 5 dias | 5 | `MinerRobot.gd` |
| Painel Solar | Energia (só de dia) | 22 kg | 6 h (360 s) | 5 | `SolarPanel.gd` |
| Condensador de Água | Água (consome 0,1 A/h) | 20 kg | 1 dia (1440) — GDD: 5 dias | 1 | `WaterCondenser.gd` |
| Hidropônica | Orgânicos | 20 kg | 1 h (60 s) | 5 | `Hidroponics.gd` |
| Estação de Síntese (Sintetizador) | Conversão química | 150 kg | 2 dias (2880) — GDD: 7 dias | 1 | `SintetyzorCons.gd` + `Sintetizor.gd` |

Valores reais no código e divergências: [[Tabela de Balanceamento]].

## Ciclo de vida (máquina de estados implícita)

```mermaid
stateDiagram-v2
    [*] --> Posicionando: botão "Construir" na UI
    Posicionando --> [*]: ESC (cancela)
    Posicionando --> AguardandoObra: clique esquerdo em local livre<br/>(desconta Metal)
    AguardandoObra --> EmConstrucao: jogador perto + botão Construct
    EmConstrucao --> AguardandoObra: botão Parar, outra obra ou entrar na nave
    AguardandoObra --> Completo: robôs designados terminam sozinhos
    EmConstrucao --> Completo: time_constructed ≥ time_to_construct
    Completo --> Quebrado: time_to_go_manutence ≥ manutence_time
    Quebrado --> EmConserto: jogador perto + botão Fix
    EmConserto --> Quebrado: botão Parar, outra obra ou entrar na nave
    EmConserto --> Completo: time_to_fix ≥ fixing_time
```

Hoje o estado é representado por **4 booleanos** (`is_in_construction`, `is_constructed`, `is_broken`, `is_being_fixed`) — ver [[Dívida Técnica#Estado por booleanos]]. A UI prevê os rótulos `Vazio / Em Construção / Quebrado(s) / Em Manutenção / Completo` (`GameManager.const_status`), mas não são usados.

## Produção
Recursos acumulam **dentro** da construção até um máximo; o jogador clica em um botão para coletar quando passar do mínimo.

| Construção | Taxa (por min de jogo) | Mín. p/ coletar | Máx. acumulado |
|---|---|---|---|
| Hidropônica | 0,003 kg | 2 | 14 (+ bônus Botânica) |
| Robô de Mineração | aleatório 0,05–0,15 kg (sorteado por instância) | 5 | 20 (+ bônus Metalurgia) |
| Condensador | 0,08 L, gastando 0,1 A/h de energia por hora (sem energia ou cheio, para) | 5 | 60 |
| Painel Solar | 0,15 A/h direto no estoque, das 06h às 18h | — | — |

## Robô de Conserto / Manutenção
- GDD: constrói e conserta automaticamente as outras construções, reduzindo o tempo **5× a 10×**.
- **Decisão (2026-12-03, Fase 3.3):** o jogador **designa** robôs prontos para cada obra ou conserto (linha `− Robôs: n (livres: m) +` abaixo do botão Construir/Consertar, com o jogador perto).
  - Cada robô designado trabalha na **velocidade do jogador (1×)**, mesmo sem o jogador por perto. Velocidade = jogador trabalhando (0 ou 1) + robôs designados → 9 robôs + jogador = 10×, dentro da faixa do GDD.
  - Robôs **livres não ajudam** (o boost global `1 + 5 × robôs` saiu).
  - Ao terminar a obra/conserto, os robôs voltam a ficar livres. Robô que quebra sai da obra (das com mais robôs primeiro).
  - Vale para obras novas e consertos de qualquer construção, inclusive outros robôs.
- Código: `ConstructionSystem.assign_robot / unassign_robot / free_robots`, `Construction.assigned_robots` (salvo), `work_rate()`. Testes em `tests/test_constructions.gd`.

## Colocação
`InstantiateConstructionsManager` instancia a cena, segue o mouse com snap de **32 px**, pinta de verde/vermelho conforme colisão e confirma com clique esquerdo. ESC cancela.

## Interface
Painel com lista de construções (ícone, título, descrição, `quantidade/máximo`, botão Construir). Conceito do GDD (fig. 2.7) mostra também **status** com cor e % de progresso.

Relacionado: [[Sintetizador]], [[Estudos]], [[Bugs Conhecidos]].

> [!note] Fase 4 — balanceamento
> Tempos e taxas acima calibrados pelo bot ([[Tabela de Balanceamento#Simulação (Fase 4)]]). A hidropônica também libera **0,1 L/min de O₂** direto no estoque (fotossíntese), mesmo com os orgânicos cheios. Painel solar: 0,25 A/h por min.
