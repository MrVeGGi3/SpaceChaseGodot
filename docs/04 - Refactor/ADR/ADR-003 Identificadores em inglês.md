---
tags: [adr, refactor, convencoes]
status: aguardando decisão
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
☐ Inglês · ☐ Português · ☐ Outro: ___
