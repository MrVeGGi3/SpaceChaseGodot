---
tags: [design, gdd, finais]
status: rascunho para revisão (textos escritos pelo Claude em 2026-12-03)
codigo: res://ui/panels/end_screen/end_screen.gd, res://localization/space_chase.csv
---

# Finais

Ao decolar (ver [[Condições de Vitória e Derrota#Decolagem (fig. 2.12, Fase 3)]]), a tela de fim mostra o **epílogo do final da partida**: 3 telas de texto com **Continuar** e depois o resumo (dias em Marte, dificuldade, imprevistos enfrentados, construções concluídas).

| Final | Dificuldade | Chaves |
|---|---|---|
| **Normal** — *Fuga de Marte* | Relax, Moderado | `ENDING_NORMAL_*` |
| **Verdadeiro** — *Volta para Casa* | Realístico | `ENDING_TRUE_*` |
| **Bônus** — *A Pane* | Interestelar | `ENDING_BONUS_*` |

Os finais já vistos ficam em `user://endings.cfg` (fora dos slots: valem para o jogo todo) e o menu principal mostra **Finais: n/3** com os nomes. `SaveSystem.unlock_ending()` / `unlocked_endings()`.

O final vem de `DifficultyProfile.extra_ending` (`GameManager.ending_id()`). Cada final tem `_NAME`, `_TITLE` e `_1`..`_3`; para mudar o número de telas, ajustar `EndScreen.ENDING_PAGES`.

> [!todo] Revisar
> Textos em pt_BR no tom de *The Martian* (seco, técnico, com humor), traduzidos para en, es, ru e cmn. Edite no `localization/space_chase.csv` (a fonte) ou aqui e me peça para levar ao CSV.

## Normal — Fuga de Marte
1. O bico remendado aguentou. O reator, montado com 3500 kg de metal marciano e muita fé, também. Marte foi ficando pequeno na janela.
2. Barry fez as contas três vezes: combustível para sair da órbita, e não muito mais. Ligou o rádio e esperou.
3. Dezessete minutos depois, uma voz da Terra: "Barry? Você está vivo?" Ele riu pela primeira vez em semanas. Voltar para casa é outra história.

## Verdadeiro — Volta para Casa
1. Oito meses de viagem. Barry racionou a comida, conversou com os robôs de conserto e perdeu no xadrez para o computador de bordo 212 vezes.
2. A reentrada sacudiu a nave mais do que qualquer tempestade de areia. O escudo térmico, que ninguém tinha testado, segurou.
3. No Pacífico, um barco de resgate o esperava. A primeira coisa que Barry pediu foi um banho. A segunda, qualquer coisa que não fosse alface.

## Bônus — A Pane
1. Em casa, os engenheiros desmontaram a nave peça por peça. Barry tinha sobrevivido ao Interestelar e agora queria uma resposta: por que ela tinha caído?
2. O relatório chegou num envelope lacrado. A pane não foi um defeito. Alguém tinha alterado o código do pouso antes da decolagem.
3. Barry leu duas vezes, guardou o envelope e olhou para o céu. Marte tinha sido a parte fácil.

Relacionado: [[Dificuldade]], [[Visão Geral]], [[Briefing de Cutscenes]] (ilustrações dos finais).
