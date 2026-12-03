---
tags: [referencia, glossario]
---

# Glossário

| Termo (pt-BR / GDD) | Identificador atual | Identificador proposto | Definição |
|---|---|---|---|
| Barry Sparks | `Player` | `Player` | O astronauta controlado pelo jogador |
| Status | — | `Vitals` | Os 5 indicadores 0–100 do personagem |
| Fadiga | `sleepy` | `rest` | Cansaço; recupera dormindo |
| Loucura | `crazyness` | `sanity` | Saúde mental; recupera com música |
| Fome | `hungry` | `satiety` | Recupera comendo orgânicos |
| Sede | `thirsty` | `hydration` | Recupera bebendo água |
| Oxigênio Respirável | `oxigen_tank` | `oxygen_tank` | O₂ do traje; cai fora da nave |
| Recursos | `GameManager.*` | `ResourceStore` | Estoques da base |
| Orgânicos | `organics` | `organics` | Comida (kg) |
| Combustível | `fuel` | — (usar H₂) | Requisito de decolagem |
| Tempo útil de construção | `time_to_construct` | `build_minutes` | Minutos de trabalho necessários |
| Manutenção / Avaria | `manutence_time`, `is_broken` | `maintenance_interval`, `State.BROKEN` | Desgaste periódico das construções |
| Robô de Conserto | `ConstructRobot`, `FixRobot` | `RepairRobot` | Designado pelo jogador para obras e consertos; trabalha sozinho (1× cada) |
| Robô de Mineração | `MinerRobot` | `MinerRobot` | Produz metal |
| Hidropônica | `Hidroponics` | `Hydroponics` | Produz orgânicos |
| Condensador de Água | `WaterCondenser` | `WaterCondenser` | Produz água |
| Painel Solar | `SolarPanel` | `SolarPanel` | Produz energia de dia |
| Estação de Síntese / Sintetizador | `Sintetizor`, `SintetyzorCons` | `Synthesizer` | Converte recursos |
| Estudos | `StudiesUI` | `Study` | Progressão passiva por XP |
| Metalurgia / Mecânica | `Mechanics`, `Mechnics` | `Metallurgy` | + metal |
| Botânica | `Botanics` | `Botany` | + orgânicos |
| Eletrônica | `Electronics` | `Electronics` | − tempo de construção de robôs |
| Foco | `current_time_focus` | `focus` | Tempo contínuo estudando; dá XP ×2 |
| Cabine / Cockpit | `Cockpit` | `Cockpit` | Onde se vê o radar e decola |
| Radar | `RadarConditionsList` | `VictoryRadar` | Checklist de vitória |
| Bico da nave | — | `nozzle` | Requisito de vitória (100 kg) |
| Reator / Hyperdrive | — | `reactor` | Requisito de vitória (3500 kg) |
| Imprevistos | `*_destruction_ratio` | `GameEventData` / `EventDirector` | Eventos aleatórios por dificuldade |
| Slot | `slot_index` | `slot` | Um dos 3 saves |
| Time scale | `Engine.time_scale` | `TimeManager.speed` | Velocidade do tempo de jogo |
