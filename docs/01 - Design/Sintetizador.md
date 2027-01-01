---
tags: [design, gdd, construcoes]
codigo: res://ui/panels/synthesizer/synthesizer_panel.gd, res://data/synthesis/
---

# Sintetizador (Estação de Síntese)

Converte um tipo de recurso em outro. Construção única (ver [[Construções]]).

## Tabela de conversão (GDD fig. 2.7)

| Entrada I | Entrada II | Saída | Razão por litro | Código |
|---|---|---|---|---|
| Hidrogênio 2 L | Combustão | Energia 4 A/h | 1 L H₂ → 2 A/h | `combustion.tres` ✅ (era 64,6; Fase 4) |
| Água 2 L | Energia 6 A/h | H₂ 2 L + O₂ 1 L | 1 L H₂O → 1 L H₂ + 0,5 L O₂, gasta 3 A/h (era 41,6) | `electrolysis.tres` ✅ |
| H₂ 2 L | O₂ 1 L | Água 2 L | 1 L H₂ + 0,5 L O₂ → 1 L H₂O | `water_synthesis.tres` ✅ (via H₂ ou O₂) |

## Interface (GDD fig. 2.8)
Três linhas entrada → saída, com a seta na mesma coluna. Campos vermelhos são digitados; os verdes são calculados (só leitura). **Confirmar** aplica todas as linhas; **Apagar** pede confirmação e zera; **Voltar** ou ESC fecha.

## Fluxo no código
1. A construção no mapa mostra o botão "Converter" quando o jogador está perto e a obra está pronta (e sem pane elétrica).
2. O botão liga `GameManager.synthesizer_requested`.
3. `SynthesizerPanel` segue essa flag para se mostrar; Voltar e ESC a desligam.
4. As taxas vêm só das receitas `SynthesisRecipe` em `data/synthesis/`, as mesmas que o bot de balanceamento usa. Mudar o `.tres` muda o jogo ([[Bugs Conhecidos#B35]]).
5. Confirmar exige algo preenchido e estoque para todas as entradas; a troca é tudo ou nada (`ResourceStore.try_exchange`).

> [!success] Problemas antigos resolvidos
> [[Bugs Conhecidos#B17]], [[Bugs Conhecidos#B18]], [[Bugs Conhecidos#B27]] e [[Bugs Conhecidos#B35]].
