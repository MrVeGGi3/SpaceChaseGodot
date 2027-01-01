---
tags: [moc, home]
atualizado: 2026-12-02
---

# 🚀 Space Chase 2.0 — Godot Edition

> [!abstract] Resumo
> Survival management 2D em Marte. O astronauta **Barry Sparks** pousou com a nave avariada e precisa gerenciar **5 status** e **6 recursos**, construir estruturas e consertar a nave para decolar.
> Engine: **Godot 4.7** · Plataformas: **PC e Web** · Fonte original: `Space Chase 2.0/SPACE CHASE GDD.pdf`

## 🧭 Mapa do vault

### 01 — Design (o que o jogo *deve* ser)
- [[Visão Geral]] — história, pilares, inspirações, loop principal
- [[Status do Jogador]] — fadiga, loucura, fome, sede, oxigênio
- [[Recursos]] — O₂, H₂, energia, orgânicos, metal, água (+ combustível)
- [[Construções]] — custos, tempos, produção, manutenção
- [[Sintetizador]] — tabela de conversão química
- [[Guia de Arte]] — estilo, prompts do Gemini e checklist de cada imagem
- [[Estudos]] — metalurgia, botânica, eletrônica
- [[Tempo e Ciclo Dia-Noite]] — relógio do jogo e time scale
- [[Condições de Vitória e Derrota]]
- [[Dificuldade]] — Relax, Moderado, Realístico, Interestelar
- [[Finais]] — epílogos Normal, Verdadeiro e Bônus
- [[Briefing de Cutscenes]] — encomenda das 13 ilustrações para um artista
- [[Interfaces]] — menus, HUD, save/load, loading, cockpit

### 02 — Arquitetura (o que o código *é* hoje)
- [[Visão Geral da Arquitetura]] — autoloads, árvore de cenas, dependências
- [[Fluxo de Cenas]]
- [[Mapa de Scripts]] — cada script e sua responsabilidade
- [[Sistema de Save]] — schema JSON atual
- [[Localização]]

### 03 — Diagnóstico
- [[Bugs Conhecidos]] — 🔴 lista priorizada com arquivo:linha
- [[Divergências GDD x Código]]
- [[Dívida Técnica]]

### 04 — Refactor
- [[Plano de Refactor]] — fases, ordem e critérios de pronto
- [[Arquitetura Alvo]]
- [[Convenções de Código]]
- [[ADR-001 Dados de balanceamento em Resources]]
- [[ADR-002 Save versionado em user]]
- [[ADR-003 Identificadores em inglês]]

### 05 — Balanceamento
- [[Tabela de Balanceamento]] — todos os números, GDD vs. código

### 07 — QA
- [[QA e UI]] — revisões do agente `qa-ui`, com capturas

### 06 — Roadmap
- [[Roadmap]]

### Referência
- [[Glossário]]
- Templates em `99 - Templates/`

## 📌 Estado atual (Fase 3 implementada, dez/2026 — falta jogar os roteiros C–H)

| Área | Estado |
|---|---|
| Loop de status + tempo | ✅ funciona |
| Construções / colocação | ✅ limites e custo aplicados |
| Sintetizador | ✅ checa estoque |
| Estudos | ✅ 5 níveis do GDD |
| Save / Load | ✅ `user://saves/`, sem duplicação |
| Game Over | ✅ 5 causas, tela de fim |
| Vitória | ✅ 4 condições com depósito na cabine; decolagem 3-2-1 |
| Finais | ✅ Normal, Verdadeiro, Bônus com epílogo; finais vistos no menu |
| Dificuldade | ✅ 4 perfis, escolha no Novo Jogo |
| Imprevistos (tempestades etc.) | ✅ 4 eventos conforme a dificuldade, aviso no HUD |
| Robôs de conserto | ✅ designados por obra, trabalham sozinhos |
| Energia | ✅ condensador, noite e sono |
| HUD | ✅ cores por faixa, contagem até a morte, cards com estados |

Detalhes em [[Bugs Conhecidos]].
