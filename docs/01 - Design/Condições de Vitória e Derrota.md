---
tags: [design, gdd, vitoria, derrota]
codigo: res://autoload/game_manager.gd, res://levels/radar_conditions_list.gd, res://levels/cockpit.gd, res://systems/survival_system.gd
---

# Condições de Vitória e Derrota

## Vitória (GDD)
O jogador vence quando consegue **tudo** abaixo e decola pela **Cabine**:

| # | Requisito (GDD) | No código |
|---|---|---|
| 1 | Consertar o **bico da nave** — 100 kg de ferro | ✅ depositar 100 kg de metal |
| 2 | **Combustível** para decolar — 5000 L de H₂ | ✅ depositar 5000 L de H₂ |
| 3 | Consertar o **reator (Hyperdrive)** — 3500 kg de metal | ✅ depositar 3500 kg de metal |
| 4 | Ter **10 Robôs de Conserto** | ✅ `fix_robots >= 10` (prontos e não quebrados) |

O feedback das condições aparece no **radar da cabine** (`RadarConditionsList`), com progresso `atual/meta` e botão **Depositar**.

> [!success] Implementado na Fase 1
> No **radar da cabine**, o jogador **deposita** metal (bico e reator) e H₂ (combustível); o progresso fica salvo (`ship` no save). Com as 4 metas cumpridas, "Decolar" abre a tela de vitória. Código: `GameManager.deposit()`, `radar_conditions_list.gd`, `cockpit.gd`, `end_screen.gd`.

## Decolagem (fig. 2.12, Fase 3)
- **Decolar sem as metas:** abre a janela "Ainda não dá para decolar" com as 4 condições (✔/✘ e `atual/meta`). Fecha com OK ou ESC.
- **Decolar com as metas:** o jogo para, contagem **3-2-1** com a cabine tremendo, "Decolagem!", fade para preto e a tela de final.
- Código: `GameManager.conditions()` / `missing_conditions()` / `condition_progress()` (também usados pelo radar), `cockpit.gd::launch()` / `finish_launch()`.

## Derrota
Qualquer status em 0 por mais tempo que o limite → Game Over. Ver tabela em [[Status do Jogador#Condições de morte (GDD)]].

> [!success] Implementado na Fase 1
> Os 5 status têm contagem de morte; a tela de Game Over mostra a causa e os dias sobrevividos, com botão para o menu.

## Finais (GDD)
Modos **Realístico** e **Interestelar** dão final adicional (*Final Verdadeiro* e *Final Bônus*); os outros, o *Final Normal*. Epílogos e resumo em [[Finais]].
