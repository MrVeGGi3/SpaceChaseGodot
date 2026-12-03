---
tags: [design, gdd, dificuldade]
status: não implementado
---

# Níveis de Dificuldade

| Modo | Perda de status/recursos | Imprevistos | Outros | Final extra |
|---|---|---|---|---|
| **Relax** | baixa | nenhum | conserto mais rápido | — |
| **Moderado** | normal | alguns, fáceis | — | — |
| **Realístico** | "realista" para o tempo do jogo | mais frequentes, consequências brandas a graves | — | Final Verdadeiro |
| **Interestelar** | absurda | muitos e graves | poucos recursos; pequenos erros matam rápido | Final Bônus |

## Estado no código
- `GameManager.game_type` existe e é salvo/exibido no slot, mas **nunca é atribuído** (fica `null`).
- `main_level.gd` declara `manutence_ratio_chance`, `storm_destruction_ratio`, `wind_destruction_ratio` — sem uso. Era o embrião dos **imprevistos**.
- Hoje a única "avaria" é determinística: cada construção quebra após `manutence_time` minutos.

## Proposta de implementação
1. `DifficultyProfile` (Resource) com multiplicadores: perda de status, perda de recursos, tempo de conserto, recursos iniciais, frequência de eventos, limites de morte.
2. Quatro arquivos `.tres` — `relax.tres`, `moderate.tres`, `realistic.tres`, `interstellar.tres`.
3. Escolha no **Novo Jogo**, antes de selecionar o slot.
4. `EventDirector` sorteia imprevistos (tempestade de areia, vento, falha elétrica) usando a frequência do perfil.

Ver [[Arquitetura Alvo]] e [[Roadmap]].

## Ideias de imprevistos
- [ ] **Tempestade de areia** — painéis solares param e podem quebrar.
- [ ] **Rajada de vento** — chance de quebrar construções expostas.
- [ ] **Vazamento de O₂** na nave — perda acelerada até consertar.
- [ ] **Pane elétrica** — sintetizador indisponível por X horas.
