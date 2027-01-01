---
tags: [design, arte, cutscenes]
status: rascunho; preencher os campos entre colchetes antes de enviar
---

# BRIEFING: Ilustrações narrativas de *Space Chase 2.0*

## 1. O projeto
Jogo 2D de sobrevivência e gerenciamento em Marte, para PC e navegador. O astronauta **Barry Sparks** pousa com a nave avariada e precisa consertá-la para ir embora. Tom de *Perdido em Marte*: seco, técnico, com humor. Nada de terror ou violência.

## 2. O pedido
**1 folha de personagem + 13 ilustrações paradas**, em tela cheia. Não é vídeo nem animação: o jogo faz um zoom lento (até 8%) e mostra o texto por cima.

| Lote | Conteúdo | Qtd. |
|---|---|---|
| 0 | Folha de personagem do Barry | 1 folha |
| 1 (essencial) | Abertura 1–3, Decolagem, Normal 3, Verdadeiro 3, Bônus 3 | 7 |
| 2 (complementar) | Normal 1–2, Verdadeiro 1–2, Bônus 1–2 | 6 |

Orçar os lotes em separado. O lote 1 só começa com o lote 0 aprovado.

## 3. Especificação técnica
| Item | Valor |
|---|---|
| Proporção | 16:9 horizontal |
| Tamanho | 3840 × 2160 px (o jogo usa uma versão reduzida) |
| Cor | sRGB, 8 bits por canal |
| Entrega final | PNG sem transparência, um por cena |
| Arquivo aberto | PSD ou KRA em camadas: fundo, personagens, primeiro plano, efeitos e luz. Fundo pintado também atrás dos personagens |
| Área do texto | **30% de baixo** calmos, escuros ou de pouco contraste, sem rosto nem objeto importante |
| Margem | nada essencial a menos de 8% das bordas, por causa do zoom |
| Texto na imagem | **nenhum**: sem letras, números, logotipos, bandeiras, assinatura ou marca-d'água. O jogo sai em 5 idiomas. Telas e papéis levam só traços e formas abstratas |
| Legibilidade | a cena precisa ser entendida a 1152 × 648 px |
| Nomes | `intro_1.png` … `intro_3.png`, `launch.png`, `ending_normal_1.png` … `_3`, `ending_true_1.png` … `_3`, `ending_bonus_1.png` … `_3`, `barry_sheet.png` |

## 4. Estilo
- **Igual à arte atual do jogo**, em anexo: contorno escuro e firme, cores chapadas, sombra em dois tons (cel shading), luz suave vinda de cima à esquerda. Se a cena tiver luz própria (alarme, fogo), ela manda.
- **Evitar:** fotorrealismo, pintura 3D, anime, pixel art.
- **Câmera livre e cinematográfica.** O mapa do jogo é visto de cima; estas cenas não precisam ser.

| Uso | Cores de partida, tiradas da arte |
|---|---|
| Marte e terra | `#B66656` `#9D6159` `#B3613F` |
| Céu de Marte | `#ECBEB3` |
| Metal e interiores | `#312B35` `#5B545D` `#556169` `#64788D` |
| Casco e traje | `#BCC7CC` `#E0DED5` |
| Visor e detalhes laranja | `#EA8F58` |
| Telas e luzes | ciano, como na cabine em anexo |

## 5. Folha de personagem (lote 0)
- Corpo inteiro: frente, perfil e costas, **com o traje e o capacete**.
- Rosto sem capacete, com 4 expressões: neutro, preocupado, rindo, desconfiado.
- **Traje já definido** (ver sprite): branco e azul-acinzentado, visor laranja, mochila de oxigênio pequena com luzes ciano, capacete um pouco grande, proporções simpáticas.
- **Rosto a desenvolver:** o sprite do jogo só sugere um rosto simples, de cabelo castanho, atrás do visor. Partir dele e chegar a um adulto com cara de engenheiro cansado e bem-humorado. Propor 2 ou 3 versões. `[idade, tom de pele, cabelo e barba, se tiver preferência]`
- Não pode lembrar ator ou pessoa real.

## 6. As cenas
| Arquivo | Cena | Emoção |
|---|---|---|
| `intro_1` | A nave, pequena, chega a Marte, enorme no quadro. Espaço escuro em volta | Calma, imensidão |
| `intro_2` | Cabine durante o pouso: alarmes vermelhos, tudo inclinado, Barry agarrado aos controles. **Pista discreta:** uma única tela segue em ciano, normal, enquanto as outras estão em alarme | Pânico |
| `intro_3` | Barry de costas, do lado de fora, olhando a nave em pé, com fumaça, bico amassado e chapas soltas. Deserto vazio | Solidão, "e agora?" |
| `launch` | O foguete consertado sobe com fogo e poeira. Painéis solares e estufa ficam para trás, no chão | Triunfo |
| `ending_normal_1` | Marte diminuindo na janela; remendos visíveis no interior da nave | Alívio |
| `ending_normal_2` | Barry sozinho junto ao rádio, luz baixa, esperando | Tensão |
| `ending_normal_3` | O rádio aceso; Barry ri, emocionado | Alegria |
| `ending_true_1` | Barry, de barba crescida, joga xadrez contra o computador de bordo e está perdendo. Um robô de conserto assiste | Humor |
| `ending_true_2` | Reentrada na Terra: nave envolta em fogo, escudo térmico em brasa | Perigo |
| `ending_true_3` | A parte da frente da nave, separada como cápsula, boia no Pacífico; barco de resgate chegando; Barry ao ar livre e sem capacete | Paz |
| `ending_bonus_1` | Hangar na Terra: engenheiros desmontam a nave; Barry observa de braços cruzados | Dúvida |
| `ending_bonus_2` | Close: as mãos de Barry com um relatório e um envelope de lacre rompido, sob luz de mesa | Suspense |
| `ending_bonus_3` | Noite na Terra: Barry de costas olha o céu, com Marte como um ponto vermelho | Desconfiança |

**Continuidade:** mesma nave, mesmo traje e mesma cabine em todas. Em `intro_2`, `ending_normal_*` e `ending_true_1`, o interior segue a cabine em anexo.

## 7. Referências em anexo
Pasta `referencias/`:

- `01_estilo_estufa.png`: estufa: **referência principal de estilo**
- `02_cabine.png`: cabine, para as cenas internas
- `03_interior_da_nave.png`: interior da nave
- `04_nave.png`: nave, vista no mapa
- `05_barry_frente.png`: Barry de frente
- `06_barry_tres_quartos_costas.png`: Barry em três quartos, de costas
- `07_barry_costas.png`: Barry de costas
- `08_robo_de_conserto.png`: robô de conserto (a moldura em volta é a oficina dele)
- `09_painel_solar.png`: painel solar
- `10_fundo_do_menu.png`: Marte visto do espaço, no menu
- `11_captura_do_jogo.png`: o jogo em andamento

Nas imagens do Barry, ignorar o ladrilho de chão e qualquer resto de fundo verde: são sobras da produção.

## 8. Etapas e aprovação
1. Folha do Barry → aprovação.
2. Miniaturas em preto e branco das cenas do lote, para aprovar composição → até 2 rodadas.
3. Uma cena finalizada (`intro_3`) para fechar o estilo → aprovação.
4. Demais cenas com cor base → 1 rodada.
5. Arte final → 1 rodada de ajustes pequenos.

Mudança pedida depois de uma etapa aprovada é orçada à parte.

## 9. Condições
- **Direitos:** cessão para uso comercial no jogo, em lojas, trailers e divulgação, sem prazo nem limite de território, por contrato escrito. O artista pode usar no portfólio depois de `[data ou lançamento]`.
- **Crédito:** nome nos créditos do jogo.
- **IA generativa:** `[permitida / não permitida]`. Para sua informação: a arte atual do jogo foi gerada com IA e ajustada.
- **Autoria:** trabalho original, sem imagens de terceiros sem licença.
- **Prazo:** `[data do lote 1]` e `[data do lote 2]`. **Orçamento:** `[valor ou faixa]`. **Pagamento:** `[ex.: 30% no início, 40% nas miniaturas, 30% na entrega]`.

**Na resposta, envie:** portfólio com ilustração de contorno e cel shading, preço por lote, prazo por lote e número de revisões incluídas.

---
Relacionado: [[Finais]], [[Guia de Arte]]. PDF e referências para enviar: `builds/briefing_cutscenes/` (fora do git).
