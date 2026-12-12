# Plano: moedas e presentes saem do código e vão para o mapa (R1)

Base: `master` 251f4f7. Nada foi implementado. As contagens de tokens vêm de um contador aproximado que escrevi (ele dá 6735 para o cart inteiro, perto dos ~6700 reais), então são estimativas.

## 0. O que a análise do `game.p8` e do `chunk.def` mostrou

| Item | Resultado |
|---|---|
| Alinhamento | **Todas** as moedas e todos os presentes estão na grade de 8 px. Não é preciso arredondar nem criar marcador de meio tile. |
| Moedas fora do chunk ou sobrepostas | Nenhuma. Nenhum presente fica sobre moeda. |
| Moedas sobre tile não vazio | **19 células** ficam sobre o **tile 55** (o poste de bengala, decorativo, flags 0): chunk (32,0) com 6 células, (64,0) com 1 e (80,0) com 12. Uma célula do mapa só guarda um tile, por isso esses casos precisam de um marcador "poste com moeda" (seção 1.3). |
| Blocos encostados | No chunk (112,0) os blocos 2-3-4-5-6 encostam uns nos outros. Agrupar por região conectada (flood fill) juntaria todos eles num único sorteio. Por isso o grupo vem do id do marcador. |
| Máximo de blocos aleatórios num chunk | 6, no chunk (112,0). |
| `rnd_cb` | Só o chunk (16,0) tem `rnd_cb=false`. Os chunks de alta velocidade não declaram o campo e herdam `true` da classe. |
| Tiles usados no mapa | Ids de 13 a 119. Nenhum id ≥ 240. Os tiles 60, 61 e 117 estão em branco. |
| Flags em uso | Bits 0 a 3. Os bits 4 a 7 estão livres em todos os sprites. |
| `__gfx__` | Tem só 88 linhas, porque o PICO-8 corta as linhas vazias do fim. Os sprites 240 a 255 ficam nas linhas 120 a 127, então o script precisa completar o `__gfx__` com zeros até 128 linhas. O logo (spr 128, 12x3) ocupa os sprites 128-139, 144-155 e 160-171. |

## 1. Representação

### 1.1 Marcadores: sprites 240-255, decodificados por `k = s & 7`

| Sprite | k | Significado | Desenhado pelo `map()`? |
|---|---|---|---|
| 240 | 0 | Slot de presente (com as odds de hoje) | não |
| 241 | 1 | Moeda fixa (substitui `rnd_cb=false`) | não |
| 242-247 | 2-7 | Moeda do grupo k: cada grupo sorteia uma vez por chunk e aparece se `rnd()>.75` | não |
| 250, 251 | 2, 3 | Igual a 242/243, só que desenhado como poste: pixels **idênticos** ao tile 55 | **sim** |
| 248, 249, 252-255 | — | Reservados (mesmo esquema, para o futuro) | sim |

- Todo marcador tem id ≥ 240, e o mapa não usa nenhum id acima de 119. Por isso o teste é só `s>=240`, sem `fget`, o que sai mais barato.
- Os marcadores ganham também o **flag 4**, só como documentação (não custa token). Com ele, um script consegue listá-los, e no editor dá para ver quais são.
- Os marcadores **nunca** têm os flags 0 a 3. O script de migração confere isso com um assert.
- Arte dos marcadores 240-247: um quadrado de 1 px de borda com a cor da moeda e o dígito k (o 240 em vermelho, de presente). Eles só aparecem no editor.
- Os blocos que passam por poste recebem k=2 ou 3 (atribuição na seção 3). Em cada bloco, as células sobre o poste usam 250/251, e as outras células usam 242/243 com o mesmo k. Assim o bloco inteiro continua num único sorteio.

### 1.2 Esconder os marcadores no desenho

- **Flag 7 = "desenhar no mapa"**. O script liga o bit 7 em **todos os sprites de 0 a 239** e de 248 a 255. Ligar em todos, e não só nos tiles hoje no mapa, faz um tile novo funcionar sem ninguém lembrar do flag.
- `draw`: `map(celx,cely,sx,sy,16,16,0x80)`. Com um só bit, a semântica de `layers` do PICO-8 não importa: tanto "todos os bits" quanto "algum bit" dão o mesmo resultado.
- A colisão (`chunk:tile` + `fget(s,flag)` com os bits 0-3) não muda, porque os marcadores têm os flags 0-3 zerados. Hoje a moeda sobre poste fica numa célula 55 (flags 0), e o 250/251 também tem flags 0-3 zerados.

### 1.3 Varredura no `init` (uma vez por chunk)

```lua
init=function(_ENV)
	add(pool,_ENV)
	local roll={}
	for i=0,255 do
		local s,x,y=mget(celx+i%16,cely+i\16),sx+i%16*8,sy+i\16*8
		if s>=240 then
			local k=s&7
			if k==0 then
				-- bloco de odds do presente, igual ao de hoje, com gift({x=x,y=y,...})
			else
				roll[k]=roll[k] or rnd()
				if (k<2 or roll[k]>.75) coin({x=x,y=y})
			end
		end
	end
end,
```

- Cada grupo sorteia uma vez (`roll[k]`), com a mesma probabilidade de 25% por bloco de hoje. Os blocos continuam independentes.
- O sorteio da escolha de chunk fica sem tabela, mas com a mesma distribuição: hoje o código faz `rnd(def)` uniforme e depois rejeita, e a rejeição dentro de uma grade uniforme dá o mesmo conjunto, uniforme.

```lua
repeat
	cx,cy=rnd(8)\1*16,rnd{0,16}
until cx>0 and (speed>2 and abs(cx-64)>16 or speed<=2 and cy<1)
chunk({sx=pool[#pool].sx+128,celx=cx,cely=cy})
```
  Até a velocidade 2, sai um destes 7 chunks: (16..112, 0). Acima dela, sai um destes 8: (16|32|96|112, 0|16). São exatamente os conjuntos de hoje.
- `game_scene.init`: `chunk.spawn(chunk.def[2],128)` vira `chunk({sx=128,celx=16})`. O `chunk()` do primeiro chunk (0,0) continua igual. A varredura não acha marcador nele, porque o tile 117 em branco tem id menor que 240.

### 1.4 CPU

- 256 iterações de `mget` + aritmética por spawn, uns ~5-10k ciclos (por volta de 2-4% de um frame de 30 fps). Isso acontece uma vez a cada 128/`speed` frames (≥ 51 frames na velocidade 2.5). As entidades criadas são as mesmas de hoje.
- Medir com `stat(1)` no harness, antes e depois do `init`. Se um dia pesar, dá para varrer só as linhas 0 a 12 (as 13-15 são chão), por +2 tokens.

## 2. Equivalência exata

| Aspecto | Equivalente? | Observação |
|---|---|---|
| Posição de cada moeda e presente | Sim, pixel a pixel | Tudo está na grade de 8 px, nenhuma entrada fica fora. |
| Probabilidade por bloco (25%) e independência entre blocos | Sim | Um k por bloco, conferido pelo verificador estático (seção 3). |
| Odds do presente | Sim | O código é o mesmo. |
| Escolha do próximo chunk | Mesma distribuição | |
| Visual do mapa | Sim | O 250/251 tem os pixels do 55. Conferido por hash de tela (seção 3). |
| Sequência de `rnd()` | **Não** | A ordem dos sorteios muda (antes eram todos os presentes e depois os blocos; agora é linha a linha). O jogo não usa `srand` nem replay, então isso não aparece no gameplay. |
| Ordem no `entity.pool` | Muda | As moedas não se sobrepõem entre si nem com presentes, então a ordem de desenho não tem efeito visível. |

## 3. Migração

### 3.1 Script Python (`tools/def_to_map.py`, ou só no scratchpad)

1. Ler `core/chunk.lua` e extrair o `chunk.def` com regex (é o mesmo parser que já usei na análise), com `celx`, `cely`, blocos, `rnd_cb` e gifts.
2. Ler `game.p8` e extrair `__gfx__` (completando até 128 linhas), `__gff__` e `__map__`.
3. Para cada chunk:
   - Se `rnd_cb=false`, todos os blocos recebem k=1.
   - Senão, os blocos com alguma célula sobre o tile 55 recebem k=2, 3 e assim por diante. Os outros recebem os k seguintes. Se passar de k=7, o script aborta.
   - Para cada célula: se o tile for 0, grava `240+k`; se for 55, grava `248+k`; qualquer outro tile aborta.
   - Cada presente grava 240 (a célula precisa estar vazia).
4. Gravar a arte dos sprites 240-247 e copiar o 55 para o 248-255. Ligar o flag 4 em 240-255 e o flag 7 em 0-239 e 248-255. Fazer um assert de que nenhum marcador tem os bits 0-3.
5. Reescrever só as seções `__gfx__`, `__gff__` e `__map__`, mantendo `__lua__`, `__label__`, `__sfx__` e `__music__` byte a byte.
6. **Verificador estático** (mesmo script, modo `--check`): ler o mapa já migrado, reconstruir os grupos (as células com o mesmo k em cada chunk) e comparar com o `def`. Cada bloco aleatório precisa ser exatamente o conjunto de células de um k, os blocos fixos ficam no k=1 e os presentes batem.

Atribuição que o script vai gerar:

| Chunk | Blocos → k | Poste |
|---|---|---|
| (16,0) | todos k=1 (fixo) | — |
| (32,0) | b2=2, b4=3, b1=4, b3=5 | b2, b4 |
| (48,0) | b1..b4 = 2..5 | — |
| (64,0) | b3=2, b1=3, b2=4, b4=5 | b3 |
| (80,0) | b2=2, b3=3, b1=4, b4=5 | b2, b3 |
| (96,0) | b1..b3 = 2..4 | — |
| (112,0) | b1..b6 = 2..7 | — |
| (16,16), (32,16), (96,16), (112,16) | 2..4 / 2..3 / 2..4 / 2..3 | — |

### 3.2 Harness de equivalência em tempo de execução

- Criar dois diretórios com `git worktree` no scratchpad: `old` (master) e `new` (branch).
- Em cada um, montar um `harness.p8`: uma cópia do `game.p8` com o `__lua__` trocado pelos mesmos `#include`, mais um `harness.lua` no lugar do `_init`/`_update`:
  - Sobrescrever `rnd`: para tabela devolve `x[1]`, senão devolve `R*(x or 1)`. Rodar com `R` ∈ {0.999, 0.8, 0.5, 0}, para cobrir tudo ligado, só grupos, nada aleatório, e cada faixa de odds do presente.
  - Para cada um dos 12 chunks do `def`, criar o chunk em `sx=0`. No old, com `chunk.spawn(def[i],0)`; no new, com `chunk({celx=..,cely=..})`. Depois fazer `printh` das moedas `(x,y)` e dos presentes `(x,y,value,sprite)` **ordenados** para `chunks_old.txt` / `chunks_new.txt`, e limpar `entity.pool` e `chunk.pool`.
  - Pixels: para cada um dos 16x2 chunks do mapa, `cls()`, desenhar como o branch desenha (`map` simples no old, `0x80` no new), calcular o hash da tela (`peek4` de 0x6000 a 0x7ffc) e fazer `printh`.
  - Medir o `stat(1)` em volta do `init`.
- Rodar `pico8 -x harness.p8` em background e matar o processo depois de ~15 s. Fazer o `diff` dos arquivos, que precisam sair idênticos, exceto a linha de CPU. Confirmar onde o `printh` grava o arquivo (diretório do cart ou home do PICO-8).
- Depois, `pico8 -x game.p8` só prova que o cart sobe até o título. Uma partida manual curta, passando dos chunks com poste e da velocidade >2, fecha a verificação.

## 4. Mudanças de código e tokens

| Arquivo | Mudança | Tokens (aprox.) |
|---|---|---|
| `core/chunk.lua` | Remover `def` (~792), `coins`, `gifts`, `rnd_cb` e `spawn`; `init` com varredura; `update` sem tabela; `map(...,0x80)` | **1145 → ~370 (−775)** |
| `entities/coin.lua` | Remover `coin.block`, que fica sem uso | **−46** |
| `scenes/game_scene.lua` | `chunk.spawn(chunk.def[2],128)` → `chunk({sx=128,celx=16})` | ~0 |
| `game.p8` | `__gfx__`, `__gff__` e `__map__` via script | 0 |
| `CLAUDE.md` | Atualizar "Scrolling world" (fim do `chunk.def`), regra do flag 7, marcadores 240-255 e "não usar as linhas de mapa 32+" | 0 |
| **Total** | | **~−820** (cart: ~6735 → ~5915) |

A economia sai maior que os ~650-700 do `expansion_research.md` porque também somem `spawn`, `coin.block` e a tabela usada na escolha do chunk. Opcional, fora do escopo: compactar o bloco de odds do presente (~30-40 tokens).

## 5. Riscos

| Risco | Mitigação |
|---|---|
| Editor do PICO-8 aberto sobrescreve o `game.p8` ao salvar (e apaga os marcadores ou desfaz o script) | Fechar o PICO-8 antes de rodar o script, commitar o resultado do script num commit só dele e reabrir o cart. Rodar o `--check` antes de cada commit que mexa no `game.p8`. |
| Marcador com flag de colisão | Assert no script: os bits 0-3 de 240-255 precisam ser 0. O harness de pixels/posições pega o resto. |
| Tile novo sem flag 7 fica invisível | O flag 7 já sai ligado em 0-239, inclusive nos slots vazios, então um sprite desenhado depois já nasce com ele. Documentar no CLAUDE.md. |
| Memória compartilhada: sprites 128-255 = linhas 32-63 do mapa | O mapa usa só as linhas 0-31. Os marcadores (240-255) ficam nas linhas 60-63 do mapa e o logo nas linhas 32-43. Nunca pintar o mapa abaixo da linha 31. Documentar. |
| Poste com moeda parece um poste comum no editor | É o preço de não mudar o visual. O `--check` lista os 250/251 de cada chunk. |
| Semântica de `layers` do `map()` | Com um bit só, as duas leituras coincidem, e o hash de tela confirma. |
| k > 7 num chunk futuro | O script aborta. Se precisar, dá para reaproveitar um k em blocos que podem ser correlacionados. |
| Sequência de RNG diferente | O jogo não usa `srand` nem replay. Fica registrado na seção 2. |

## 6. Ordem de trabalho e esforço

| # | Passo | Esforço |
|---|---|---|
| 1 | Branch. Escrever o script Python (migração + `--check`) e rodar, com o PICO-8 fechado. Commit só dos assets. | 1,5-2 h |
| 2 | Abrir no editor: conferir os marcadores e o flag 7, e salvar uma vez para normalizar o arquivo. Rodar de novo o `--check`. | 20 min |
| 3 | Código: `chunk.lua`, `coin.lua`, `game_scene.lua`. Contar os tokens no PICO-8 (Ctrl+P no editor de código). | 45 min |
| 4 | Harness old/new: posições, presentes, hash de tela e CPU. Diff limpo. | 1,5-2 h |
| 5 | `-x` de boot + partida manual (chunks com poste, chunk (112,0) e velocidade >2) | 30 min |
| 6 | Atualizar o CLAUDE.md e o README de `docs/plans`. PR. | 20 min |
| | **Total** | **~5-6 h (um dia curto)** |
