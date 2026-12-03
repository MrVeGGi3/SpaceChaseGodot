---
tags: [arquitetura, cenas]
---

# Fluxo de Cenas

> Nomes de cena e nó depois da Fase 2 (ver [[Mapa de Scripts]]).

```mermaid
flowchart TD
    I[ui/menus/intro/introduction.tscn<br/>logo + detecção de idioma] -->|Timer| M[main_menu.tscn]
    M -->|Novo Jogo| S1[SlotSelectScreen<br/>is_new_game = true]
    M -->|Continuar| S2[SlotSelectScreen<br/>is_new_game = false]
    M -->|Opções| O[OptionsMenu]
    M -->|Sair| Q((quit))
    S1 -->|slot + confirmar| L[loading_screen.tscn<br/>timer fixo]
    S2 -->|slot + confirmar| L
    L -->|change_scene| ML[levels/main_level.tscn]
    ML -->|ESC| PM[PauseMenu]
    PM -->|Menu Principal| M
    PM -->|Salvar/Carregar| SL[SaveLoadPanel]
```

## Dentro do MainLevel (troca por visibilidade)

```mermaid
stateDiagram-v2
    Fora: Fora da nave (Player + SpaceShuttle visíveis)
    Dentro: InsideSpaceShuttle
    Cabine: Cockpit
    Radar: RadarConditionsList
    Fora --> Dentro: botão "Entrar" na área da nave
    Dentro --> Fora: "Sair"
    Dentro --> Cabine: "Cabine"
    Cabine --> Dentro: "Voltar"
    Cabine --> Radar: clicar no painel
    Radar --> Cabine: fechar / ESC
```

`GameManager.is_player_outside` controla se o O₂ do tanque cai (fora) ou recarrega (dentro).

## Passagem de dados entre cenas
Via autoload `GameManager`:
- `slot_index` — qual slot foi escolhido.
- `is_new_game` — se `MainLevel._ready()` deve iniciar valores ou chamar `_load(slot_index)`.

> [!note]
> O load roda dentro de `MainLevel._ready()`, que pega o `SaveManager` do slot pela `SaveLoadScreen` interna. Cenas de jogo dependem da tela de save para existir.

Relacionado: [[Sistema de Save]], [[Interfaces]].
