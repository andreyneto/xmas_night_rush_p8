# Xmas Night Rush: roteiro de expansão inspirado em Jetpack Joyride

Base: master `346ce25`. Nada foi implementado. As contagens de tokens são estimativas, porque não tenho o contador oficial do PICO-8. Um contador aproximado que escrevi dá cerca de 6630 tokens para o código atual, perto dos 6579 que você informou, então dá para confiar nas ordens de grandeza.

---

## 1. O que torna Jetpack Joyride (JJ) rejogável

| Sistema do JJ | Como funciona | Por que prende |
|---|---|---|
| **Loop central** | Um botão (subir/cair), corrida infinita, velocidade crescente | Fácil de aprender, morte rápida, "só mais uma" |
| **Missões em trio** | 3 objetivos ativos por vez, sorteados de um pool. Cada um dá estrelas, e as estrelas sobem o nível, que paga moedas. Muitas missões pedem jogar *diferente* (ex.: bater em zapper, andar X metros num veículo) | Dá um objetivo novo a cada partida e muda o jeito de jogar, não só "ir mais longe" |
| **Veículos** | Pickup no meio da fase. Muda o controle e funciona como **vida extra**: se o veículo é atingido, ele explode e o jogador continua | Variedade de movimento e perdão de um erro |
| **Gadgets** | 2 ou 3 perks passivos comprados na loja e equipados antes da corrida (ex.: ímã de moedas) | Builds e progressão de longo prazo |
| **Perigos telegrafados** | **Míssil**: um ícone na borda da tela acompanha a altura do jogador, depois trava, pisca, faz som e dispara. Vêm também em salvas. **Zappers**: obstáculos fixos de layout. **Lasers**: uma faixa horizontal fica carregando (aviso) e depois dispara por um tempo | O perigo é justo: dá para ler e reagir, então a morte parece culpa do jogador |
| **Padrões de moedas** | Moedas em formatos (setas, palavras, desenhos) | Recompensa visual e caminhos ótimos para dominar |
| **Final Spin** | Fichas coletadas na corrida viram giros num caça-níquel no fim. Prêmios: moedas, *head start*, reviver e outros | A derrota acaba com uma recompensa e ameniza a frustração |
| **Reviver / Head start** | Consumíveis: continuar depois de morrer, ou começar já longe | Dá valor às moedas |
| **Marcador de recorde** | Uma placa no cenário mostra onde foi o seu melhor | Meta visível dentro da corrida |
| **Meta / loja** | Moedas compram gadgets, visuais e consumíveis | Progressão entre partidas |

**O núcleo da rejogabilidade** são três sistemas: (1) **missões**, que dão um objetivo novo e jeitos diferentes de jogar; (2) **economia** de moedas, loja e final spin; (3) **perigos telegrafados**, que garantem mortes justas.

---

## 2. O que o jogo já tem (o ponto de partida)

- Velocidade sobe com marcos de distância, pontos e moedas (`increase_speed`). A 2.5 o jogo vira um runner só de pulo, usando os chunks de `cely=16`.
- `snowball` (`entities/snowball.lua`) já é o "míssil": um ícone fixo na borda direita, que deriva para cima ou para baixo por 3 s, pisca com som por 1 s e então dispara. **Ele não segue o Noel**, e essa é a peça que falta para ficar com a sensação do JJ.
- Já existe um sistema de stats em `achievement_manager.update` (d, c, p, g, b, s, h, t, r) e um badge animado (`achievement_badge`). As missões podem reaproveitar os dois quase de graça.
- Cartdata: slots 0 a 7 estão em uso. A loja também vai precisar de slots, então **combinem a alocação** com o agente da loja.
- Assets livres: sfx 14 a 63; sprites 176 a 255 (a metade de baixo da folha), desde que o mapa não use as linhas 32 a 63.

---

## 3. Propostas: adaptação natalina original

Tokens são o custo líquido estimado. "Loja" diz a relação com o plano da loja de moedas.

### P1. Bola de neve teleguiada (a mira segue o Noel)
- **O que é**: durante os 3 s de mira, o ícone da bola acompanha o `y` do Noel (até uns 0.5 px por frame). Na hora do aviso ele trava, pisca e dispara, como o míssil do JJ.
- **Por que diverte**: hoje a bola às vezes nasce numa faixa que não ameaça ninguém. Seguindo o Noel, toda bola vira uma decisão: pular ou mudar de altura na hora certa.
- **Código**: em `snowball.update`, troque o bloco `ud` por algo como `if(not wrn) y+=mid(-.5,scene.current.player.y+4-y,.5)`, e remova `ud` e o `rnd` no `init`.
- **Tokens**: cerca de 0, possivelmente negativo.
- **Arte/sfx**: nenhum.
- **Risco retrô**: nenhum.
- **Loja**: neutro.
- **Atenção**: o viés intencional de spawn em `y=80` (comentário em `game_scene`) deixa de importar. Vale testar se a bola não fica difícil demais na velocidade máxima.

### P2. Rajada de bolas (salva)
- **O que é**: de vez em quando nascem 2 ou 3 bolas com o disparo escalonado em cerca de 0.4 s, em alturas diferentes ou todas mirando o Noel.
- **Por que diverte**: é o pico de tensão do JJ, e cria padrões que o jogador aprende a ler.
- **Código**: o `init` passa a respeitar um atraso (`st=time()+(dl or 0)`), e o spawn em `game_scene.update` vira um laço quando `speed>=1.8`.
- **Tokens**: cerca de 20 a 30.
- **Arte/sfx**: nenhum novo. Talvez tocar o aviso só na primeira bola.
- **Risco**: baixo.
- **Loja**: neutro.
- **Atenção**: compatível com o comportamento intencional de "bolas back to back".

### P3. Placa do recorde no cenário
- **O que é**: um poste com uma plaquinha "BEST"/"RECORDE" aparece no chão exatamente na distância do seu recorde.
- **Por que diverte**: é uma meta visível dentro da corrida, e passar pela placa é um momento de vitória. Custa pouquíssimo.
- **Código**: em `game_scene.draw`, `local bx=32+(high_distance()-score.distance)*8-score.steps`, e desenhar se `0<bx<128` e `high_distance()>0`. Precisa de um novo par em `strings`.
- **Tokens**: cerca de 35 a 45.
- **Arte**: 1 sprite 8x16, ou só `line` + `print`.
- **sfx**: opcional, um "ding" ao passar.
- **Risco**: nenhum. É bem NES.
- **Loja**: neutro.

### P4. Cartas ao Noel (missões em trio)
- **O que é**: 3 cartas ativas, cada uma um objetivo de **uma corrida**: "pegue 80 moedas", "corra 400m", "pegue 6 presentes", "faça 1500 pontos", "pegue um presente de 500". Ao cumprir uma, o badge existente aparece, você ganha moedas (que entram no total) e a carta é trocada por outra no fim da corrida.
- **Geração procedural, sem lista**: o tipo é sorteado entre os stats d, c, p, g e b, e a meta é `base[tipo]*(1+nivel\3)`, onde nível é o número de cartas já cumpridas (1 slot). Cada slot guarda `meta*8+tipo` (3 slots).
- **Por que diverte**: é o sistema de rejogabilidade número 1 do JJ, porque cada partida ganha um motivo novo. Também alimenta a economia da loja.
- **Código**:
  - extrair os `stats` de `achievement_manager.update` para uma função compartilhada (isso já economiza tokens);
  - checar as cartas no mesmo laço;
  - mostrar as 3 cartas na tela de `game_over_scene` (3 linhas, com ✓ nas cumpridas);
  - criar uma função `add_total(n)` para somar ao total de moedas em dois números (hoje esse código está inline no game over, e **a loja precisa da mesma função**).
- **Tokens**: cerca de 180 a 230.
- **Arte**: o ícone de carta é opcional, dá para reusar o troféu 120.
- **sfx**: reusar o 11.
- **Strings**: 5 verbos EN/PT.
- **Risco retrô**: baixo, desde que fique como texto simples no game over e sem pop-ups explicativos (respeita "sem tutorial").
- **Loja**: **complementa** (é fonte de moedas). Os slots de cartdata precisam ser coordenados.

### P5. Rena de resgate (o "veículo")
- **O que é**: um pickup raro (um sino ou uma rédea) aparece no lugar de um presente. O Noel monta numa rena, que também muda o movimento: **pulo duplo**. A rena absorve **um** golpe:
  - bola de neve: a rena foge, o Noel pisca por cerca de 1 s e fica invulnerável;
  - queda em buraco: a rena dá um impulso para cima ao chegar em `y>=120`;
  - esmagamento na parede: a rena vai embora e o Noel ganha um empurrão para a direita.
- **Por que diverte**: no JJ, o veículo é ao mesmo tempo variedade e perdão. Aqui ele substitui o "reviver" sem quebrar a regra dos 3 s depois da morte.
- **Código**:
  - `santa.lua`: flag `rena`; nas três condições de morte, `if rena then perde_rena() else morre`; o pulo duplo usa `landed`;
  - `chunk.init`: chance do pickup nos slots de presente;
  - nova entidade pequena ou reuso de `gift` com um `kind`.
- **Tokens**: cerca de 180 a 250, conforme a cobertura de pit e parede.
- **Arte**: rena 16x16 com 2 a 4 quadros, mais o sprite do pickup.
- **sfx**: pegar a rena e perder a rena.
- **Risco retrô**: baixo, é bem "power-up de NES".
- **Risco técnico**: médio, porque o caso do esmagamento contra parede interage com `left_limit` e precisa de playtest.
- **Loja**: **complementa**. A loja pode vender "começar montado na rena", que equivale ao head start do JJ.

### P6. Varal de pisca-pisca (o "laser")
- **O que é**: uma fiada de luzinhas atravessa a tela numa altura fixa (fixa na tela, como os lasers do JJ). Por cerca de 1.5 s ela pisca apagada, com som de zumbido; depois acende forte e é mortal por cerca de 1 s; então some.
- **Por que diverte**: é o oposto da bola. A bola baixa obriga a **pular**; o varal no alto obriga a **não pular**. Juntos, criam padrões de verdade. E é muito natalino.
- **Código**: nova entidade `lights` com uns 80 a 100 tokens (`pset` em laço com cores alternadas, sem sprite) e checagem de colisão com o player junto do `snowball:each("detect")`. Spawn por marco, como a bola, só com `speed>=1.5`.
- **Tokens**: cerca de 110 a 140, mais 1 linha no `include` do `game.p8` se for um arquivo novo.
- **Arte**: nenhuma (é desenhado com primitivas).
- **sfx**: o zumbido do aviso e o "acende".
- **Risco**: baixo. Atenção à justiça: escolher alturas que sempre deixem caminho, e evitar sobrepor com a rajada de bolas.
- **Loja**: neutro.

### P7. Azevinho espinhoso / brasa de chaminé (o "zapper" de layout)
- **O que é**: um tile mortal no mapa (azevinho no chão, brasa saindo de chaminé). Um flag novo, `hazard=4`, e o Noel morre ao tocar.
- **Por que diverte**: dá variedade ao design dos chunks sem precisar de entidades. O custo fica no editor de mapa, não no código.
- **Código**: `flags.hazard=4`, mais uma condição `or collide_map(_ENV,"down",flags.hazard)` na morte em `santa.update`, mais o tile desenhado nos chunks.
- **Tokens**: cerca de 15.
- **Arte**: 1 ou 2 tiles.
- **Risco**: baixo. O trabalho está no redesign dos chunks: chunk e `def` têm que ser editados juntos, ou fazer isso depois da R1.
- **Loja**: neutro.

### P8. Saco-surpresa (o "final spin")
- **O que é**: na tela de game over, 3 "rolos" com os sprites de presente 48 a 51 giram sozinhos e param um por um, com um bip a cada parada. Três iguais pagam moedas (100/250/500/1000 conforme o presente); dois iguais pagam um prêmio pequeno. Uma rodada por corrida; quem pegou mais presentes ganha mais uma. Sem prompt: gira sozinho, e ❎ continua reiniciando na hora.
- **Por que diverte**: a derrota termina com uma expectativa. Há precedente NES: o jogo de cartas e a roleta de fim de fase do Super Mario Bros. 3.
- **Código**: `game_over_scene` (estado dos rolos em `update`, desenho em `draw`), mais `add_total(n)` (a mesma da P4).
- **Tokens**: cerca de 140 a 180.
- **Arte**: nenhuma nova.
- **sfx**: o tique do rolo e o jingle de prêmio.
- **Risco retrô**: baixo a médio, porque caça-níquel tem cara de mobile. Ajuda manter o visual de "saco/presentes".
- **Loja**: **depende da loja**. Sem um lugar para gastar moedas, o prêmio não vale nada. Fica para depois da loja.

### P9. Padrões de moedas desenhados (árvore, estrela, "NOEL")
- **O que é**: blocos de moedas em formatos, como no JJ.
- **Por que diverte**: recompensa visual e rotas ótimas para dominar.
- **Hoje**: cada formato custa tokens em `chunk.def`, porque cada bloco retangular sai por cerca de 13 tokens.
- **Depois da refatoração R1**: custo **zero** em tokens, porque se desenha no editor de mapa.
- **Loja**: neutro.

### P10. Ímã, sorte e turbo (os "gadgets")
- **O que é**: perks passivos.
  - **Ímã**: moedas num raio vêm até o Noel, cerca de 25 tokens no `coin.update`.
  - **Sorte**: muda as odds dos presentes em `chunk.init`, cerca de 10 tokens.
  - **Começar com rena**: depende da P5.
  - **Turbo inicial**: depois do ➡️, começa em `speed` 1.5, cerca de 10 tokens.
- **Por que diverte**: é a progressão de longo prazo.
- **Loja**: **são o conteúdo natural da loja**. Passe isso para o agente da loja, não implemente em separado. O turbo respeita o "começar no ➡️".

### P11. Reviver (o "second wind")
- **Não recomendo.** Exigiria um prompt na hora da morte, o que conflita com "sem prompts" e com os 3 s fixos depois da morte. **A rena (P5) entrega o mesmo perdão** sem interromper o fluxo.

### P12. Bônus da Noite de Natal (ligado ao "relógio da noite")
- **O que é**: o PICO-8 lê a data e a hora locais (`stat(90)` a `stat(95)`). Em 24 e 25 de dezembro, as moedas valem dobrado e aparece uma estrela no HUD. Se o "relógio da noite" for adiante, ele pode usar a mesma leitura (por exemplo, o céu ficar mais escuro perto da meia-noite real).
- **Tokens**: cerca de 20 a 30.
- **Risco**: baixo.
- **Loja**: complementa, porque gera mais moedas.

---

## 4. Ranking (diversão por token)

| # | Proposta | Tokens | Arte/SFX | Diversão | Loja | Nota |
|---|---|---|---|---|---|---|
| 1 | P1 Bola teleguiada | ~0 | — | ★★★★ | neutro | Melhor custo-benefício do roteiro |
| 2 | P3 Placa do recorde | ~40 | 1 sprite | ★★★ | neutro | Meta visível |
| 3 | P2 Rajada de bolas | ~25 | — | ★★★ | neutro | Picos de tensão |
| 4 | P4 Cartas ao Noel | ~200 | — | ★★★★★ | **complementa** | Maior ganho de rejogabilidade |
| 5 | P5 Rena de resgate | ~220 | sprites + 2 sfx | ★★★★★ | complementa | O "veículo"; precisa de playtest |
| 6 | P6 Varal pisca-pisca | ~125 | 2 sfx | ★★★★ | neutro | Contraponto à bola |
| 7 | P7 Azevinho/brasa | ~15 | 1–2 tiles | ★★ | neutro | Melhor depois da R1 |
| 8 | P8 Saco-surpresa | ~160 | 2 sfx | ★★★ | **depende** | Só depois da loja |
| 9 | P9 Padrões de moedas | 0 depois da R1 | mapa | ★★ | neutro | Vem junto com a R1 |
| 10 | P12 Noite de Natal | ~25 | — | ★★ | complementa | Sazonal e barato |
| — | P10 Gadgets | — | — | — | **são a loja** | Passar ao agente da loja |
| — | P11 Reviver | — | — | — | conflita | Descartado (a P5 substitui) |

---

## 5. Refatorações que liberam tokens

| # | Refatoração | Economia estimada | Observação |
|---|---|---|---|
| **R1** | **Coin layouts e slots de presente para o mapa.** <br>• Usar um tile "moeda" (flag 4) e um tile "slot de presente" (flag 5) no próprio chunk. <br>• `chunk.init` varre as 16x16 células e cria `coin` ou `gift`. <br>• Para o mapa não desenhar esses marcadores, todo tile visível ganha o flag 7 e o desenho vira `map(...,0x80)`. <br>• O `rnd_cb` (25% dos blocos aparecem) vira grupos: 2 ou 3 tiles-marcador diferentes (flags 4, 5 e 6), cada grupo ligado ou desligado por sorteio no chunk. | **~650 a 700** (o `chunk.def` mede ~790 tokens; a varredura custa ~50 a 80) | O maior ganho do projeto. Elimina o risco "chunk e def fora de sincronia" do CLAUDE.md. Habilita P7 e P9 a custo zero. Trabalho: passar os ~45 blocos e ~15 slots para o editor de mapa, e reconferir os flags dos tiles. Atenção ao logo de título (spr 128, nas linhas compartilhadas): não usar as linhas de mapa 32+. |
| R1-alt | O `def` vira uma string por chunk (`split`) | ~600 | Menos trabalho de mapa, mas não habilita a P9 de graça. |
| R2 | `setmusicspeed`: 5 `poke` viram um laço; `increase_speed`: a cadeia de `elseif` vira uma fórmula | ~45 | Trivial. |
| R3 | `score.get*`: 6 getters viram 1 genérico | ~40 | Trivial. |
| R4 | `snowball`: 3 `dust()` viram um laço; o `init` duplicado do `entity` vira `entity.init(_ENV)` antes do resto | ~35 | Trivial. |
| R5 | Extrair os `stats` do `achievement_manager` | ~10, mais o reuso na P4 | Fazer junto com a P4. |

Microrefatorações R2 a R4: **~120 tokens** em uma tarde, com risco baixíssimo.

---

## 6. Roteiro em fases

**Orçamento**: ~1600 livres. A loja (planejada em paralelo) vai consumir uma parte que eu desconheço; chuto 300 a 500. Por isso a R1 aparece cedo.

| Fase | Conteúdo | Tokens (líquido) | Saldo aprox.* |
|---|---|---|---|
| **1. "Perigo justo"** | P1 + P2 + P3, mais R2–R4 no mesmo PR para compensar | +65 − 120 = **−55** | ~1650 |
| **2. "Cartas ao Noel"** | P4 com R5 e `add_total` (que a loja também usa) | **+200** | ~1450 |
| — | **Loja** (outro agente) | +300..500 ? | ~1000 |
| **3. Refatoração R1** | Moedas e presentes no mapa; P7 e P9 no mesmo passo | **−650 + 15** | ~1650 |
| **4. "Rena de resgate"** | P5, mais "começar com rena" na loja | **+220** | ~1430 |
| **5. "Varal de luzes"** | P6 | **+125** | ~1300 |
| **6. "Saco-surpresa"** | P8, mais P12 se quiser | **+160..190** | ~1100 |
| Reserva | Trilha sonora completa (só assets, 0 tokens além de entradas no `setmusicspeed`), fundo parallax (custa tokens: medir quando o mockup fechar) | — | — |

\* O saldo assume 400 tokens para a loja e ignora o parallax e o relógio.

**Dependências**:
- A P8 só depois da loja.
- A P7 e a P9 ficam muito mais baratas depois da R1.
- A P4 e a loja compartilham `add_total` e precisam combinar os slots de cartdata.
- Se a loja for grande (mais de 600), puxe a R1 para antes da Fase 2.

**Verificação**: `pico8 -x` só prova que o cart sobe. Cada fase pede playtest manual, principalmente a P1 em velocidade 2.5 (pode ficar difícil demais) e a P5 com esmagamento contra parede.

---

## Fontes
- [Jetpack Joyride, Wikipedia](https://en.wikipedia.org/wiki/Jetpack_Joyride)
- [Giant Bomb, Jetpack Joyride](https://www.giantbomb.com/games/3030-36260/)
- [Windows Central, review](https://www.windowscentral.com/jetpack-joyride-review-windows-phone)
- [Adrian Crook, Design breakdown: Jetpack Joyride](https://adriancrook.com/?p=4709)
- [Game Developer, "Enjoyride"](https://gamedeveloper.com/design/enjoyride)
- [Jetpack Joyride Wiki, Missions](https://jetpackjoyride.fandom.com/wiki/Missions?oldid=7662)
- [Swipe This!, Game Design Spotlight: Jetpack Joyride](https://www.oreilly.com/library/view/swipe-this-the/9781119940531/19_9781119940531-pp08.ef.html)
- [Apple App Store, Jetpack Joyride](https://apps.apple.com/gb/app/jetpack-joyride/id457446957)
