---
tags: [design, arte, prompts]
atualizado: 2026-12-07
---

# Prompts de Arte

Prompts **prontos para colar** no Gemini, um por arquivo. Regras, tamanhos, pipeline e checklist ficam no [[Guia de Arte]].

> [!info] Como usar
> 1. Abra **uma conversa por seção** (o Gemini mantém o estilo dentro da conversa).
> 2. Onde diz 📎, anexe a imagem indicada antes de colar.
> 3. Copie o bloco inteiro (botão no canto do bloco) e cole. Não precisa editar nada.
> 4. Peça "3 variations" se quiser opções; salve com o nome do título do bloco.
>
> Se o estilo mudar (ex.: paleta com os hex da âncora), me peça para atualizar todos os blocos de uma vez, em vez de editar um por um.

## Checklist de geração
O que já foi gerado (original em `art_source/`) e o que falta. Nos blocos abaixo, ✅ no título = já gerado. Problemas de cada imagem ficam nas pendências do lote 1 no [[Guia de Arte]].

**1–2. Âncora e construções** (6/6)
- [x] `hydroponics` (âncora)
- [x] `solar_panel`
- [x] `rassor`
- [x] `repair_robot`
- [x] `synthesizer`
- [x] `water_condenser`

**3. Quadros de animação** (4/8)
- [x] `repair_robot_1..4`
- [ ] `water_condenser_1..4` (só o `_4` gerado, guardado em `art_source/` até sair o resto)

**4. Construções quebradas** (6/6)
- [x] `broken/hydroponics`
- [x] `broken/solar_panel`
- [x] `broken/rassor`
- [x] `broken/repair_robot`
- [x] `broken/synthesizer`
- [x] `broken/water_condenser`

**5. Ícones** (20/22)
- [ ] `icons/resources/` energy, hydrogen (saíram como a estufa: refazer **sem** anexar a âncora)
- [x] `icons/resources/` metal, organics, oxygen_tank, water
- [x] `icons/status/` satiety, hydration, rest, sanity, oxygen_tank
- [x] `icons/studies/` botany, electronics, metallurgy, book, clock
- [x] `icons/tools/` hammer, repair_robot
- [x] `icons/events/` wind_gust, power_outage, sandstorm, oxygen_leak

**6. Fundos e telas cheias** (6/6)
- [x] `space_background`
- [x] `space_shuttle` (interior)
- [x] `cockpit`
- [x] `mars_i`
- [x] `mars_ii`
- [x] `radar`

**7. Nave no mapa** (1/1)
- [x] `sprites/space_shuttle.png` (veio com um pedaço de chão embaixo; ver pendências do lote 2)

**8. Chão de Marte** (1/1)
- [x] `mars_ground`

**9. Jogador (Barry)** (5/15)
- [x] `idle_down` (restos verdes nas bordas)
- [x] `idle_up`
- [x] `idle_side` (saiu de costas: refazer com o prompt corrigido)
- [ ] `walk_down_1..4`
- [x] `walk_up_1`
- [x] `walk_up_2`
- [ ] `walk_up_3`, `walk_up_4`
- [ ] `walk_side_1..4`

## 1. Imagem âncora (primeiro de tudo)
Conversa nova, **sem anexo**. Gere, escolha a melhor e aprove: ela vira a referência de todas as outras.

#### ✅ `images/constructions/hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Subject: a hydroponic greenhouse module: a low rectangular white base with a transparent dome, rows of green lettuce and plants inside, small grow lights. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 5:4.
```

## 2. Construções
Mesma conversa da âncora (ou nova com 📎 `hydroponics.png`).

#### ✅ `images/constructions/solar_panel.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a ground solar panel array: four dark blue photovoltaic panels on a tilted metal frame. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 4:3.
```

#### ✅ `images/constructions/rassor.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a small mining rover robot with two drum-shaped digging wheels at front and back and a compact body. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 4:3.
```

#### ✅ `images/constructions/repair_robot.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a repair robot station: a boxy maintenance robot with two articulated arms and a tool rack. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 1:1.
```

#### ✅ `images/constructions/synthesizer.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a chemical synthesizer machine: a compact module with two pressurized tanks, pipes and a small control screen. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 1:1.
```

#### ✅ `images/constructions/water_condenser.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: an atmospheric water condenser: a vertical cylindrical tank with cooling fins and a small water gauge. It is a prefabricated module of a small Mars base, sitting on reddish dusty ground
(do not draw the ground, only a small contact shadow under the object). Proportions about 1:1.
```

## 3. Quadros de animação
📎 a construção **pronta** correspondente. Gere do 4 (completo) para trás: anexe sempre o último quadro gerado. Alinhe as camadas no GIMP depois.

#### ✅ `sprites/repair_robot/repair_robot_4.png`
📎 `repair_robot.png`
```
Using the attached image, draw frame 4 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the complete robot, identical to the attached image. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### ✅ `sprites/repair_robot/repair_robot_3.png`
📎 `repair_robot.png` ou o `repair_robot_4.png` já gerado
```
Using the attached image, draw frame 3 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the robot body assembled but without outer panels, cables visible. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### ✅ `sprites/repair_robot/repair_robot_2.png`
📎 `repair_robot.png` ou o `repair_robot_3.png` já gerado
```
Using the attached image, draw frame 2 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the bare metal frame of the robot on the foundation, no panels. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### ✅ `sprites/repair_robot/repair_robot_1.png`
📎 `repair_robot.png` ou o `repair_robot_2.png` já gerado
```
Using the attached image, draw frame 1 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: only the concrete foundation and scaffolding, no robot yet. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### `sprites/water_condenser/water_condenser_4.png`
📎 `water_condenser.png`
```
Using the attached image, draw frame 4 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the water gauge is completely full. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### `sprites/water_condenser/water_condenser_3.png`
📎 `water_condenser.png` ou o `water_condenser_4.png` já gerado
```
Using the attached image, draw frame 3 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the water gauge is two thirds full. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### `sprites/water_condenser/water_condenser_2.png`
📎 `water_condenser.png` ou o `water_condenser_3.png` já gerado
```
Using the attached image, draw frame 2 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the water gauge is one third full. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

#### `sprites/water_condenser/water_condenser_1.png`
📎 `water_condenser.png` ou o `water_condenser_2.png` já gerado
```
Using the attached image, draw frame 1 of 4 of the same object in exactly the same position, size, angle and framing.
Only change: the water gauge is empty. Everything else must be identical. Same style, outline and palette.
Solid pure green background (#00FF00), no text.
```

## 4. Construções quebradas
📎 a construção **pronta** de mesmo nome. Salvar em `images/constructions/broken/`.

#### ✅ `images/constructions/broken/hydroponics.png`
📎 `hydroponics.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
the dome is cracked, plants are wilted and brown, grow lights off. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

#### ✅ `images/constructions/broken/solar_panel.png`
📎 `solar_panel.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
two panels cracked and covered in red dust, frame slightly bent. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

#### ✅ `images/constructions/broken/rassor.png`
📎 `rassor.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
one digging drum detached and lying on its side, body dented. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

#### ✅ `images/constructions/broken/repair_robot.png`
📎 `repair_robot.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
one arm hanging limp, a panel open with loose cables. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

#### ✅ `images/constructions/broken/synthesizer.png`
📎 `synthesizer.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
one tank dented and leaking vapor, control screen dark. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

#### ✅ `images/constructions/broken/water_condenser.png`
📎 `water_condenser.png`
```
Using the attached image, draw the same object in exactly the same position, size, angle and framing, but broken and needing repair:
cooling fins bent, gauge glass cracked, a small puddle stain at the base. A thin wisp of dark smoke and a few small orange sparks. Keep the same style, outline and palette; everything else identical.
Solid pure green background (#00FF00), no text.
```

## 5. Ícones
Conversa nova com 📎 `hydroponics.png`. Salvar em `icons/<pasta>/`, 256×256.

#### `icons/resources/energy.png`
📎 `icons/resources/metal.png` (**não** a estufa: com ela o Gemini desenhou a estufa)
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the icon style of the attached reference image exactly. Draw only the icon object: no building, no greenhouse, no plants, no ground.
Subject: a simple game UI icon of a lightning bolt inside a battery. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### `icons/resources/hydrogen.png`
📎 `icons/resources/metal.png` (**não** a estufa: com ela o Gemini desenhou a estufa)
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the icon style of the attached reference image exactly. Draw only the icon object: no building, no greenhouse, no plants, no ground.
Subject: a simple game UI icon of a blue gas canister marked only with a color stripe. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/resources/metal.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a stack of two metal ingots. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/resources/organics.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a bowl of fresh green salad. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/resources/oxygen_tank.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a white oxygen tank with a cyan valve. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/resources/water.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a water droplet. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/status/satiety.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a stomach with a fork (hunger). Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/status/hydration.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a glass of water. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/status/rest.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a crescent moon with three small floating sleep bubbles (no letters). Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/status/sanity.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a stylized head with a small brain or swirl. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/status/oxygen_tank.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of an astronaut oxygen mask. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/studies/botany.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a sprouting leaf in a test tube. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/studies/electronics.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a microchip. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/studies/metallurgy.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a gear over an anvil. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/studies/book.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of an open book. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/studies/clock.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a round clock. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/tools/hammer.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a hammer and a wrench crossed. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/tools/repair_robot.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of the head of a small boxy repair robot with one cyan eye. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/events/wind_gust.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of three curved wind lines blowing small pebbles. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/events/power_outage.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a lightning bolt crossed out, dark red. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/events/sandstorm.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of a swirling orange dust cloud over a small sun. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

#### ✅ `icons/events/oxygen_leak.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a simple game UI icon of an oxygen tank with a crack and white gas escaping. Very readable silhouette at small size (40 pixels),
thick outline, at most three colors, slight 3/4 angle. Square composition with even margins.
```

## 6. Fundos e telas cheias
Conversa nova com 📎 `hydroponics.png`. 1920×1080, fundo opaco (sem verde).

#### ✅ `backgrounds/space_background.png`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: Mars seen from orbit, stars, a thin atmosphere glow. Leave the left third calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

#### ✅ `backgrounds/space_shuttle.png`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: interior of a small spaceship cabin with a bunk, food and water dispensers and a console. Leave the center calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

#### ✅ `cockpit/cockpit.png`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: spaceship cockpit with a large window showing the Martian surface and control panels. Leave the bottom third calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

#### ✅ `backgrounds/mars_i.jpeg`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: Martian landscape at midday with a small rover in the distance. Leave the bottom quarter calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

#### ✅ `backgrounds/mars_ii.jpeg`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: Martian landscape at dusk with a small base of white modules in the distance. Leave the bottom quarter calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

#### ✅ `radar/radar.png`
📎 `hydroponics.png`
```
Wide 16:9 background for a 2D Mars survival game, same illustrated style as the attached image
(bold dark outlines, flat colors, two-tone cel shading, light from the top-left, rusty Mars palette with slate-blue and cyan technology).
Scene: circular green radar screen, empty, with grid rings, seen straight on. Leave the center calm and low-detail so UI can sit on top. No text, no letters, no logos, no watermark.
```

## 7. Nave no mapa
📎 `hydroponics.png`. Salvar em `sprites/space_shuttle.png` (hoje 377×661; o importador encaixa nesse tamanho, retrato).

#### ✅ `sprites/space_shuttle.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a small crewed spaceship standing upright on its landing legs, ready for takeoff: white and slate-blue hull with orange
heat-shield panels, two side boosters, a cockpit window with cyan glow and a short boarding ramp. Tall portrait proportions about 4:7.
Do not draw any ground, dirt patch or landing pad under it: the legs stand directly on the green background.
```

> [!note] Interior da nave
> Não precisa gerar objetos do interior: desde 2026-12-03 a cama, os dispensers e o console desenhados no fundo são as áreas clicáveis.

## 8. Chão de Marte (mapa)
#### ✅ `images/backgrounds/mars_ground.png`
📎 `hydroponics.png` · exportar 1024×1024 e conferir a emenda no GIMP
```
Seamless tileable texture of red Martian ground seen from directly above (top-down), for a 2D game map.
Fine reddish-orange sand with scattered small pebbles, a few darker rocks and very subtle shallow craters.
Same illustrated style as the attached image: flat colors, soft cel shading, light from the top-left.
Low contrast so buildings stand out on top. No objects, no text, square image, edges must tile seamlessly.
```

## 9. Jogador (Barry)
Conversa nova com 📎 `hydroponics.png`. Gere o `idle_down` primeiro; nos outros, anexe também o `idle_down`.

#### ✅ `sprites/player/idle_down.png`
📎 `hydroponics.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: standing still, facing the camera.
```

#### ✅ `sprites/player/idle_up.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: standing still, back to the camera.
```

#### ✅ `sprites/player/idle_side.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: standing still, seen exactly from the side in profile, body and helmet visor facing right (not toward or away from the camera).
```

#### `sprites/player/walk_down_1.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking facing the camera, frame 1 of a 4-frame walk cycle (left foot forward), same framing as the attached idle image.
```

#### `sprites/player/walk_down_2.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking facing the camera, frame 2 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```

#### `sprites/player/walk_down_3.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking facing the camera, frame 3 of a 4-frame walk cycle (right foot forward), same framing as the attached idle image.
```

#### `sprites/player/walk_down_4.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking facing the camera, frame 4 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```

#### ✅ `sprites/player/walk_up_1.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking back to the camera, frame 1 of a 4-frame walk cycle (left foot forward), same framing as the attached idle image.
```

#### ✅ `sprites/player/walk_up_2.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking back to the camera, frame 2 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```

#### `sprites/player/walk_up_3.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking back to the camera, frame 3 of a 4-frame walk cycle (right foot forward), same framing as the attached idle image.
```

#### `sprites/player/walk_up_4.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking back to the camera, frame 4 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```

#### `sprites/player/walk_side_1.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking to the right seen exactly from the side in profile, frame 1 of a 4-frame walk cycle (left foot forward), same framing as the attached idle image.
```

#### `sprites/player/walk_side_2.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking to the right seen exactly from the side in profile, frame 2 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```

#### `sprites/player/walk_side_3.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking to the right seen exactly from the side in profile, frame 3 of a 4-frame walk cycle (right foot forward), same framing as the attached idle image.
```

#### `sprites/player/walk_side_4.png`
📎 `hydroponics.png` + `idle_down.png`
```
Game asset for a 2D survival game set on Mars. Top-down 3/4 view, camera looking down at about 45 degrees.
Clean stylized illustration, bold dark outlines, flat colors with two-tone cel shading, soft light from the top-left.
Palette: rusty Mars oranges and ochres for terrain; white, light grey and slate-blue metal for technology; small cyan accents for lights and screens.
Single object, centered, fully visible, nothing cropped. Solid pure green background (#00FF00), no shadow on the background,
no text, no letters, no logos, no watermark, no frame, no border.
Match the style of the attached reference image exactly.
Subject: a full-body astronaut character in a white and slate-blue Mars suit with an orange visor and a small backpack oxygen tank with cyan lights. Friendly proportions, slightly large helmet.
No ground, no floor tile, no base and no other objects: only the character and a tiny soft shadow under the feet. Pose: walking to the right seen exactly from the side in profile, frame 4 of a 4-frame walk cycle (feet passing), same framing as the attached idle image.
```
