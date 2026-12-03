---
tags: [adr, refactor, convencoes]
status: aceita
data: 2026-12-02
---

# ADR-003 — Identificadores em inglês

## Contexto
O código mistura inglês e português e tem muitas grafias diferentes para o mesmo conceito ([[Dívida Técnica#Nomes inconsistentes]]). O projeto é público no GitHub e faz parte de portfólio (bootcamp DIO/Santander).

## Opções
| | Inglês | Português |
|---|---|---|
| Consistência com a API do Godot | ✅ | ❌ |
| Leitura por recrutadores/estrangeiros | ✅ | ⚠️ |
| Proximidade com o GDD (em pt-BR) | ⚠️ precisa de [[Glossário]] | ✅ |
| Esforço | renomear quase tudo | renomear quase tudo também |

## Proposta
**Identificadores, arquivos e commits em inglês**; documentação (este vault), GDD e comentários de design podem continuar em português. O [[Glossário]] faz a ponte entre os termos.

## Decisão
☑ **Inglês** (2026-12-03). Identificadores, nomes de arquivo, pastas, nós de cena e chaves de tradução em inglês e `snake_case`/`PascalCase` conforme [[Convenções de Código]]. Comentários, docs e GDD seguem em português.

## Implementação
- `refactor(structure)` — pastas `entities/`, `levels/`, `ui/`, `localization/`; acaba `Data/` × `data/`.
- `refactor(naming)` — classes, variáveis, métodos de sinal, ~100 nós e chaves de tradução.
- `refactor(assets)` — `Assets/` → `assets/` com nomes em inglês; `.import` movidos junto (uids preservados).
- Exceções: arquivos de modelos 3D mantêm o nome (o modelo referencia as texturas por nome); strings da migração de save v0 mantêm os nomes antigos de propósito.
