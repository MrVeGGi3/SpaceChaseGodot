---
tags: [design, gdd, vitoria, derrota]
codigo: res://autoload/game_manager.gd, res://ui/panels/takeoff/takeoff_panel.gd, res://levels/cockpit.gd, res://systems/survival_system.gd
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

Requisitos, depósitos e o botão Decolar ficam num painel só, **Preparar a decolagem** (`ui/panels/takeoff/`), aberto pelo console ou pelo radar da cabine. Cada linha deposita **+100** ou tudo o que couber, dizendo quanto vai gastar. *(2027-01-01; antes eram duas telas com a mesma lista.)*

> [!success] Implementado na Fase 1
> Na **cabine**, o jogador **deposita** metal (bico e reator) e H₂ (combustível); o progresso fica salvo (`ship` no save). Com as 4 metas cumpridas, "Decolar" abre a tela de vitória. Código: `GameManager.deposit()`, `takeoff_panel.gd`, `cockpit.gd`, `end_screen.gd`.

## Decolagem (fig. 2.12, Fase 3)
- **Decolar sem as metas:** abre o painel de preparação, que lista o que falta; o botão Decolar dele só liga com tudo pronto. Fecha com Voltar ou ESC.
- **Decolar com as metas:** o jogo para, contagem **3-2-1** com a cabine tremendo, "Decolagem!", fade para preto e a tela de final.
- Código: `GameManager.conditions()` / `missing_conditions()` / `condition_progress()` (usados pelo painel), `cockpit.gd::launch()` / `finish_launch()`.

## Derrota
Qualquer status em 0 por mais tempo que o limite → Game Over. Ver tabela em [[Status do Jogador#Condições de morte (GDD)]].

> [!success] Implementado na Fase 1
> Os 5 status têm contagem de morte; a tela de Game Over mostra a causa e os dias sobrevividos, com botão para o menu.

## Finais (GDD)
Modos **Realístico** e **Interestelar** dão final adicional (*Final Verdadeiro* e *Final Bônus*); os outros, o *Final Normal*. Epílogos e resumo em [[Finais]].
