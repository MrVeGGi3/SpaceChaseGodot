---
tags: [design, gdd]
fonte: SPACE CHASE GDD.pdf (cap. 1)
---

# Visão Geral

## Premissa
**Barry Sparks** acaba de aterrissar em Marte numa missão espacial. A nave está avariada e precisa de manutenção. Barry precisa sobreviver com os recursos que tem até conseguir sair de Marte.

## Ficha
| | |
|---|---|
| Gênero | Survival Management 2D |
| Plataformas | PC, Web |
| Engine | Godot 4.7 (renderer `mobile`) |
| Origem | Remake do primeiro jogo do autor, feito em Construct; adaptado para o Bootcamp Santander/DIO |
| Idiomas | pt_BR, en, es, ru, cmn — ver [[Localização]] |

## Inspirações
- **The Martian** (Andy Weir) — história.
- **Random Space: Survival** (Alexander Tavintsev) — mecânica principal.

## Loop principal

```mermaid
flowchart LR
    A[Status caem com o tempo] --> B{Dentro da nave?}
    B -- Sim --> C[Comer / Beber / Dormir / Tocar música<br/>gasta Orgânicos, Água, tempo]
    B -- Não --> D[Construir / Consertar / Coletar<br/>gasta Metal + tempo útil]
    D --> E[Recursos sobem]
    C --> A
    E --> F[Sintetizador converte recursos]
    F --> G[Estudos melhoram produção]
    G --> D
    E --> H{Condições de vitória?}
    H -- Sim --> I[Decolar 🚀]
```

1. Status ([[Status do Jogador]]) e recursos ([[Recursos]]) se esgotam com o passar do tempo ([[Tempo e Ciclo Dia-Noite]]).
2. **Fora da nave**, o jogador constrói e mantém [[Construções]], que geram recursos.
3. **Dentro da nave**, recupera status consumindo recursos.
4. O [[Sintetizador]] converte recursos entre si; os [[Estudos]] melhoram a produção.
5. Ao cumprir as [[Condições de Vitória e Derrota|condições de vitória]], decola pela cabine.

## Pilares de design (propostos)
> [!tip] Sugestão para o refactor
> Estes pilares não estão escritos no GDD; servem para decidir o que entra e o que sai.

1. **Gerenciamento tenso, não punitivo** — o jogador sempre vê a ameaça chegando (barras, cores, alertas).
2. **Tempo é o recurso central** — acelerar, pausar, dormir e construir competem pelo mesmo relógio.
3. **Ciência plausível** — conversões químicas e números inspirados em dados reais (curiosidades no loading).

## Espaços do jogo
`Fora da Nave ⇄ Dentro da Nave ⇄ Cabine de Decolagem` — ver [[Interfaces]] e [[Fluxo de Cenas]].
