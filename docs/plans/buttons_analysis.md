# Xmas Night Rush: usar ⬆️ ⬇️ 🅾️ na corrida?

Análise feita sobre o master 346ce25, sem nenhuma alteração no repositório.

## 1. Mapa atual de entradas

| Cena | Botão | Ação | Ref |
|---|---|---|---|
| title | ⬆️ / ⬇️ | move a seleção do menu (`btnp`) | scenes/title_scene.lua:41, :45 |
| title | ❎ | confirma a opção | scenes/title_scene.lua:50 |
| title | 🅾️ ⬅️ ➡️ | nada | - |
| game (antes de correr) | ➡️ | `speed=1`, começa a corrida (`btnp(1)`) | scenes/game_scene.lua:20 |
| game | ❎ (segurar) | pulo com pulso + extensão por até 7 frames, buffer de 4 frames | entities/santa.lua:46-101 |
| game | ⬅️ / ➡️ | acelera para os lados, vira o sprite e anima a corrida | entities/santa.lua:107-114 |
| game | ⬆️ ⬇️ 🅾️ | **livres** | - |
| game_over | ❎ | joga de novo | scenes/game_over_scene.lua:24 |
| game_over | 🅾️ | volta ao menu | scenes/game_over_scene.lua:28 |
| hs | 🅾️ | volta | scenes/hs_scene.lua:5 |
| achievements | ⬇️ / ⬆️ | rola a lista | scenes/achievements_scene.lua:7, :11 |
| achievements | 🅾️ | volta | scenes/achievements_scene.lua:15 |

O que vale observar:
- Em velocidade máxima (2.5) o ⬅️➡️ quase não muda nada (`left_limit` sobe e Santa só se segura no lugar, santa.lua:159-162). Então o jogo já **converge sozinho para um botão** nas fases finais.
- O game over aparece 3 s depois da morte (game_scene.lua:85). Se 🅾️ virar botão de jogo, quem estiver apertando 🅾️ sem parar pode cair no menu sem querer quando a tela de game over chega. Hoje o mesmo já acontece com ❎ (reinicia), mas aí o efeito é inofensivo.
- Os flags de tile são só floor/ceiling/snow/slip (core/utils.lua:11-16). Não existe plataforma vazada (one-way) hoje.

## 2. Candidatos

Os custos de token são estimativas para a versão mínima. O orçamento atual é ~6579/8192 (sobram ~1600).

| Ideia | Diversão | Combina com JJ / NES? | Tokens | Riscos |
|---|---|---|---|---|
| **A. 🅾️ como pulo alternativo** (`btn(❎) or btn(🅾️)` em santa.lua:46) | Zero mecânica nova, só conforto: o jogador escolhe a tecla (Z ou X) e a mão do controle | Sim: continua um botão de ação. É a convenção de muitos carts PICO-8 | ~4 | O choque no game over (🅾️ = menu) descrito acima. Dá para resolver exigindo um tempo mínimo ou trocando para "qualquer botão = jogar de novo", mas isso custa tokens e muda o menu |
| **B. ⬆️ como pulo alternativo** | Ajuda quem joga só com as setas (casual, web) | Neutro. No NES pular era A, não ⬆️ | ~4 | Na d-pad, e principalmente na d-pad de toque do mobile, ➡️ com o polegar escorregando vira diagonal ⬆️➡️ e solta pulos involuntários. **Não recomendo.** |
| **C. ⬇️ = fast-fall** (no ar, soma gravidade extra / zera `jump_strenght`) | Média-alta: corrige o pulo longo demais, ajuda a pegar moedas embaixo e fugir de bolas de neve altas | Fere o "um botão" do JJ, mas é bem NES (Mario 3, Shovel Knight) | ~10-15, ou ~30-50 com sprite, sfx e poeira de ground-pound | Mesma diagonal do mobile: ⬇️➡️ acidental derruba Santa num buraco. Também mexe no tuning de pulo ajustado com cuidado (buffer, pulso, 7 frames) e muda a dificuldade de todos os chunks já desenhados |
| **D. Pulo curto vs alto** | Já existe: o pulo é variável (segurar ❎ = mais alto, santa.lua:69-76) | - | 0 | Não usa botão novo. Só listei para não duplicar |
| **E. ⬇️ atravessa plataforma vazada (bengala doce)** | Alta em platformer, baixa em runner: com scroll forçado a decisão "descer agora" é rara e cara | Pouco JJ, mais Mario/Sonic | ~40-70 (novo flag, colisão condicional) + trabalho de mapa nos chunks e nos `chunk.def` | Abre um sistema de level design novo. Acidente com ⬇️ no mobile. Pede algum aviso, e o dono não quer tutorial |
| **F. 🅾️ ativa power-up** (ex.: rena de resgate) | Média: dá decisão tática | **Contra** o JJ, onde veículo e power-up são automáticos ao pegar | ~15-30 + UI de "carregando" | Mais uma coisa para ensinar sem tutorial. Num jogo de reflexo, botões perto (Z/X lado a lado) geram apertos trocados |
| **G. Trenó: ⬆️⬇️ controlam a amplitude da onda** | Alta *se* o trenó existir | O JJ resolve todos os veículos com o mesmo botão único, cada um com física própria. ⬆️⬇️ quebra isso | O trenó em si custa algo como 300-600. O input é marginal (~10) | Mobile: d-pad de toque é ruim para controle fino e contínuo. Também cria duas "linguagens" de controle |
| **G'. Trenó com ❎ (segurar = amplitude cresce, soltar = amortece)** | Alta, e o jogador já sabe usar porque é o mesmo gesto de "segurar pra subir mais" do pulo | Totalmente JJ | Igual ao G | Nenhum risco novo de input |

Sobre as plataformas:
- **Web/itch teclado:** Z/C/N = 🅾️ e X/V/M = ❎ ficam lado a lado. Com A, qualquer dos dois pula, o que *reduz* erros. Com F, um botão do lado com outra função *gera* erros.
- **Mobile:** o layout de toque do PICO-8 mostra d-pad + 2 botões. Usar ⬆️/⬇️ como ação durante a corrida é a pior opção aqui por causa das diagonais. Os dois botões funcionarem igual (A) é a melhor.
- **Gamepad:** A/B mapeiam para 🅾️/❎. Muita gente pula instintivamente com o botão "de baixo" (A no Xbox), que nem sempre cai no ❎. A resolve isso.
- **⬇️ e o pause:** o menu de pausa é Enter/P (ou o botão de pausa no touch e o Start no gamepad), não ⬇️. Nenhum conflito.

## 3. Recomendação

**Base: manter o jogo de um botão.** É a escolha certa para a referência (JJ), para o gosto do dono (NES, sem tutorial) e para o orçamento de tokens. O ⬅️➡️ já some como decisão em velocidade máxima, então a identidade já é "corra e pule".

- **Agora:** **A, o 🅾️ como sinônimo de pulo** (~4 tokens). Não é mecânica nova, só acessibilidade: mão esquerda/direita, convenção de gamepad, mobile com os dois botões úteis. Junto, verificar o choque no game over (🅾️ = menu chegando enquanto o jogador ainda aperta). A correção mais barata é deixar o game over aceitar entrada só depois de um pequeno atraso, ou passar a usar ❎ = jogar de novo e ⬅️ (ou só o título) para o menu. Decidir na hora de implementar.
- **Mais tarde, condicional:** **C (⬇️ fast-fall)**, *só* se os playtests mostrarem frustração com pulos que "flutuam" por cima de moedas e bolas de neve quando chegarem os volleys. Mesmo assim, prefiro primeiro ajustar a gravidade e o pulso do pulo, que não custa input novo. Se entrar, pegar só ⬇️ puro (sem ⬅️➡️ junto) para reduzir acidentes de diagonal no mobile.
- **Trenó:** controlar com **❎ (G')**, não com ⬆️⬇️. Segurar aumenta a amplitude e soltar amortece, igual ao "segurar pra subir mais" do pulo e ao padrão de veículos do JJ. Os chunks planos e os volleys maiores funcionam igual com esse controle.
- **Rena de resgate, missões, loja:** tudo automático ao pegar ou fora da corrida. Pulo duplo = segundo ❎ no ar. Nenhum botão novo.
- **Nunca (para este jogo):** B (⬆️ pula, diagonais do mobile), E (plataforma vazada: custo de mapa e de tokens alto para pouco valor num runner) e F (botão de ativar power-up: anti-JJ e propenso a apertos trocados com o pulo).
