---
tags: [design, gdd, estudos]
codigo: res://ui/panels/studies/, res://data/studies/
---

# Estudos

O jogador pode estudar para melhorar produção e construção. Três áreas.

## Tabela (GDD fig. 2.9)

| Conhecimento | Efeito | LVL1 | LVL2 | LVL3 | LVL4 | LVL5 |
|---|---|---|---|---|---|---|
| Metalurgia | + metal dos robôs | 2–4 kg | 5–7 kg | 8–10 kg | 11–13 kg | 14–18 kg |
| Botânica | + orgânicos (teto e produção) | 1–2 kg | 3–5 kg | 7–9 kg | 11–13 kg | 15 kg |
| Eletrônica | − tempo de construção de robôs | 80 min | 160 min | 200 min | 240 min | 288 min |
| **XP p/ nível** (s reais) | | 1440 | 2000 | 2100 | 2300 | 2500 |

## Como funciona no código
- Lista (`studies_panel.tscn`): um card (`study_card.tscn`) por área, com para que serve, nível e progresso.
- As três áreas usam a mesma cena, `study_panel.tscn`; a subclasse só define `study`. Números em `data/studies/*.tres` ([[Bugs Conhecidos#B45]]).
- A tela mostra nível, XP, tempo até o próximo nível (já contando o foco), bônus atual e o do próximo nível.
- **XP sobe enquanto a tela está aberta** (1 XP por minuto de jogo).
- **Foco**: após 50 min de jogo com a tela aberta, o XP vira **2×**. Fechar zera o foco.
- Abrir Obras encerra o estudo. O visual vem de `ui/themes/slate_panel.tres`, o mesmo da janela da decolagem.
- O bônus do nível atual é escrito em `GameManager.*_bonus` todo frame.

> [!bug] Progressão quebrada (código antigo, corrigido nas Fases 1 e 2)
> - `_upgrade_level()` compara `int` com `"1"`, `"2"`… (strings) → o XP necessário fica em 1440 para sempre.
> - Arrays têm só 5 posições (nível 0–4); exibir "próximo nível" no nível 4 acessa índice 5 → **crash**. Nível 5 do GDD não existe.
> - Valores aleatórios (`randi_range`) são sorteados quando o nó é criado e **não são salvos** → mudam a cada load.
> - Eletrônica é aplicada a **todas** as construções (GDD: só robôs) e não ao Robô de Conserto. Subtrai 400 s de construções de 60 s → tempo negativo → construção instantânea.
> - Load de estudos (`load_studies_stats`) nunca é chamado; e carrega Eletrônica duas vezes, Mecânica nunca.
> - Mecânica é chamada de "Mechnics" internamente e "Metalurgia" no GDD.

## Decisões
- [x] Estudar **só exige a tela aberta** (não ocupa o personagem como dormir): o custo é o tempo em que o jogador não está construindo nem coletando. *(2026-12-03; confirmado e aplicado em 2027-01-01: com o estudo aberto o Barry não anda e a obra dele pausa, [[Bugs Conhecidos#B44]])*
- [x] Faixa aleatória, sorteada **na subida de nível** e salva (Fase 1).
- [x] Botânica **aumenta a produção** da hidropônica na mesma proporção do teto: teto 14 + bônus 7 → produz 1,5× (`ProductionData.bonus_boosts_rate`). Metalurgia continua só no teto. *(2026-12-03)*

Relacionado: [[Construções]], [[Tabela de Balanceamento]].
