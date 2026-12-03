---
tags: [design, gdd, construcoes]
codigo: res://scripts/constructions/Sintetizor.gd, res://scripts/constructions/SintetyzorCons.gd
---

# Sintetizador (Estação de Síntese)

Converte um tipo de recurso em outro. Construção única (ver [[Construções]]).

## Tabela de conversão (GDD fig. 2.7)

| Entrada I | Entrada II | Saída | Razão por litro | Código |
|---|---|---|---|---|
| Hidrogênio 2 L | Combustão | Energia 129,2 A/h | 1 L H₂ → 64,6 A/h | `hidro_to_energy_rate = 64.75` ⚠️ |
| Água 2 L | Energia 83,2 A/h | H₂ 2 L + O₂ 1 L | 1 L H₂O → 1 L H₂ + 0,5 L O₂, gasta 41,6 A/h | `water_to_energy_rate = 41.6` ✅ |
| H₂ 2 L | O₂ 1 L | Água 2 L | 1 L H₂ + 0,5 L O₂ → 1 L H₂O | via H₂ ✅ · via O₂ ❌ |

## Interface (GDD fig. 2.8)
Três linhas `INPUT → OUTPUT`. Campos *Autofill* calculam a contrapartida automaticamente. Botão **SINTETIZAR** aplica todas as linhas; **Apagar** pede confirmação e zera.

## Fluxo no código
1. `SintetyzorCons` (o objeto no mapa) mostra o botão "abrir" quando o jogador está perto e a obra está pronta.
2. O botão seta `GameManager.can_activate_sint_ui = true`.
3. `Sintetizor` (a UI) verifica essa flag **todo frame** e se mostra/esconde.

> [!bug] Problemas
> - Não verifica se há recursos suficientes → estoques ficam negativos.
> - Ao digitar O₂ na linha 3, água resultante = `O₂ / 2` (deveria ser `O₂ × 2`).
> - `reset_values()` não zera nada (itera sobre cópias).
> - Botão "Voltar" esconde a UI, mas a flag continua `true` → reabre no frame seguinte.
> - `SintetyzorCons` nunca chama `set_initial_status` → custo 0 e tempo 0 (constrói instantâneo e de graça).
> - `Sintetizor` herda de `Construction` sem ser uma construção.
> Detalhes: [[Bugs Conhecidos]].

## Proposta para o refactor
Modelar cada receita como `Resource` (`SynthesisRecipe`: entradas, saídas, energia) e gerar a UI a partir da lista — ver [[Arquitetura Alvo]].
