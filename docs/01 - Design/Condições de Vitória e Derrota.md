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

## Derrota
Qualquer status em 0 por mais tempo que o limite → Game Over. Ver tabela em [[Status do Jogador#Condições de morte (GDD)]].

> [!success] Implementado na Fase 1
> Os 5 status têm contagem de morte; a tela de Game Over mostra a causa e os dias sobrevividos, com botão para o menu.

## Finais (GDD)
Modos **Realístico** e **Interestelar** dão final adicional (*Final Verdadeiro* e *Final Bônus*). Conteúdo dos finais ainda não definido. Ver [[Dificuldade]].
