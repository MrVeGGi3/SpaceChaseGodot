---
tags: [arquitetura, i18n]
---

# Localização

## Arquivos
- Fonte: **`localization/space_chase.csv`** (desde a Fase 3; a planilha `space_chase.xlsx` ficou desatualizada nas renomeações da 2.9 e não é mais a fonte).
- Godot importa o CSV e gera `*.translation` para `en`, `pt_BR`, `cmn`, `es`, `ru`.
- Idioma inicial: `introduction.gd` usa `OS.get_locale_language()`; `pt` → `pt_BR`, desconhecido → `en`.
  - ⚠️ A lista de suportados não inclui `ru`, então russo cai para inglês.

## Como os textos são aplicados hoje
> [!success] Fase 2.8 (2026-12-03)
> Textos fixos das cenas agora são a **chave** no próprio nó (`text`/`title`); o Godot traduz e reage à troca de idioma. `scripts/localization/` foi apagado e os `_process` que só faziam `tr()` saíram de 10 scripts. `tests/test_localization.gd` varre todas as cenas e falha se uma chave faltar em algum idioma ou se o nó estiver com tradução desligada.
> Textos montados em código (status, estudos, janelas de salvar) continuam com `tr()` no momento em que são mostrados.

### Antes
Scripts dedicados (`scripts/localization/*.gd`) e vários outros fazem, **em todo frame**:
```gdscript
func _process(delta):
    label.text = tr("CHAVE")
```

> [!tip] Godot já faz isso sozinho
> Em `Control`s (Label, Button, Window.title…), basta colocar a **chave** no texto do nó no editor: com `auto_translate_mode` ligado (padrão), o Godot traduz e reage à troca de idioma (`NOTIFICATION_TRANSLATION_CHANGED`). Os 9 scripts de localização e as dezenas de `tr()` em `_process` podem ser apagados.

## Problemas
- Textos **hardcoded em português**: curiosidades do loading, `"Construído"` (SpawnButton), `"Construct"/"Fix"` (botões de obra), `"Não Criado"` (slot vazio), mensagens de estudo (`"kg de"`, `"horas de"`), `GameManager.const_status`.
- Lógica de idioma específica (`if locale == "cmn"`) para ordem de palavras em `studies.gd` → usar placeholders na própria tradução (`"+{amount} kg de {resource}"`).
- Chave com espaço: `"NO_ITENS_TO FLIGHT"`.
- `cons_localization.gd` usa `CONS_SOLAR_PANEL` como descrição do painel (título repetido).
- Curiosidade incorreta: "O primeiro homem a pisar na Lua: Yuri Gagarin em 1961" — Gagarin foi o primeiro humano **no espaço** (1961); o primeiro na Lua foi Neil Armstrong (1969).

## Proposta
1. ~~Colocar as chaves direto nos nós e remover os scripts de `scripts/localization/`.~~ ✅ Fase 2.8
2. Mover curiosidades e textos hardcoded para o CSV.
3. Usar `tr("KEY").format({...})` com placeholders nomeados.
4. Persistir o idioma escolhido em `user://settings.cfg`.
