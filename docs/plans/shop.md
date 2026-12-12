# Loja de moedas: plano

Baseado em `master` 346ce25. Nada foi implementado. Os tokens são estimativas contadas à mão pelas regras do PICO-8 (`,` `.` `:` `)` `end` `local` não contam). Confira no contador do editor (canto inferior direito) depois de implementar.

**Resumo:** a loja só tem cosméticos feitos com `pal()`, então não precisa de sprite novo. O saldo é **calculado**, os slots 4-5 nunca são reduzidos e a conquista "piggy bank" continua correta. O MVP custa ~380 tokens e a versão mínima ~250.

---

## 1. Renda de moedas (a base dos preços)

### Moedas que aparecem por chunk (lido de `chunk.def`)

Cada bloco de moedas tem 25% de chance de aparecer (`rnd()>0.75`) quando `rnd_cb` é true. A exceção é `def[2]`, que sempre aparece e também é o chunk inicial.

| def | celx,cely | moedas nos blocos | esperado |
|---|---|---|---|
| 2 | 16,0 | 10 (fixo) | 10 |
| 3 | 32,0 | 7+6+6+16=35 | 8,75 |
| 4 | 48,0 | 6+6+12+6=30 | 7,5 |
| 5 | 64,0 | 10+3+6+4=23 | 5,75 |
| 6 | 80,0 | 32+32+32+16=112 | 28 |
| 7 | 96,0 | 6+4+4=14 | 3,5 |
| 8 | 112,0 | 6+8+6+6+6+6=38 | 9,5 |
| 9-12 | linha 16 | 8, 9, 9, 8 | ~2,1 cada |

- Até a velocidade 2 (só cely 0): média 73/7 ≈ **10,4 moedas/chunk**.
- Acima da velocidade 2 (def 2,3,7,8 e 9-12): 40,25/8 ≈ **5 moedas/chunk**.
- 1 chunk = 128 px = **16 m** (a distância sobe 1 a cada 8 px). Então 100 m ≈ 6,25 chunks ≈ 65 moedas na tela (≈31 em alta velocidade).
- Suponho que o jogador pegue entre 40% e 60% delas.

| perfil | distância | conta | moedas/corrida |
|---|---|---|---|
| iniciante | ~150 m | 9,4 chunks × 10,4 × 50% | **~45** (bate com "pocket money" = 50) |
| médio | ~400 m | 25 × 10,4 × 50% | **~120** |
| bom | ~1000 m | 37,5 × 10,4 × 50% + 25 × 5 × 50% | **~250** ("golden sack" = 300 é o desafio) |

Uso **~80 moedas/corrida** como média de um jogador regular. Para medir de verdade, no seu save a média é `total / corridas` = `(dget(4)*10000+dget(5)) / dget(7)`.

### Curva de preço (em corridas médias)

| preço | corridas | papel |
|---|---|---|
| 100 | 1-2 | primeira compra quase imediata |
| 150-300 | 2-4 | meta da semana |
| 500 | ~6 | meta média |
| 1000 | ~12 | item de status |
| 2000 | ~25 | item aspiracional (depois do MVP) |

Comprar o MVP inteiro custa 2300 moedas ≈ 29 corridas, o que conversa com "stubborn elf" (25 corridas). Saves antigos já chegam com saldo, então veteranos compram na hora. Isso é bom: é a recompensa pelas moedas que até agora "não serviam".

---

## 2. Catálogo

Tipos: **C** = cosmético, **K** = consumível de uma corrida, **P** = upgrade permanente.

| # | en / pt | tipo | preço | efeito | por que é divertido | risco de balanço |
|---|---|---|---|---|---|---|
| 1 | classic / classico | C (traje) | 0 | traje vermelho padrão (permite "desequipar") | volta ao original | nenhum |
| 2 | elf suit / roupa de elfo | C (traje) | 100 | `pal(8,11) pal(2,3)`, Noel verde | primeira compra rápida | nenhum |
| 3 | frost suit / roupa de gelo | C (traje) | 250 | `pal(8,12) pal(2,1)`, azul | combina com a neve | nenhum |
| 4 | shadow suit / roupa sombria | C (traje) | 500 | `pal(8,5) pal(2,0)`, "Krampus" | visual noturno, raro | nenhum |
| 5 | gold suit / roupa de ouro | C (traje) | 1000 | `pal(8,10) pal(2,9)` | troféu ambulante | nenhum |
| 6 | snow dust / poeira de neve | C (rastro) | 0 | poeira branca padrão | desequipar o rastro | nenhum |
| 7 | gold dust / po dourado | C (rastro) | 150 | `dust.clr=10`: pulo, aterrissagem e corrida soltam pó dourado | feedback em todo pulo | nenhum |
| 8 | candy dust / po de bala | C (rastro) | 300 | `dust.clr=14` (rosa) | combina com as bengalas doces | nenhum |
| 9 | aurora sky / ceu aurora | C (céu) | 2000 | gradiente do céu em verde (1→3, 2→1) | meta de longo prazo, muda a tela toda | nenhum; **fazer depois do parallax** |
| 10 | golden bell / sino dourado | C (som) | 400 | moeda toca a sfx 14 (nova, sino) em vez da 5 | som novo a cada moeda | nenhum, mas precisa compor 1 sfx |
| 11 | wool hat / gorro de la | K | 75 cada | absorve **uma** bola de neve por corrida (não protege de buraco nem parede) | segunda chance | **alto**: distorce recordes e a conquista "brain freeze" |
| 12 | coin magnet / ima | P | 1500 | moedas a menos de 16 px vão até o Noel | coleta fácil | **muito alto**: infla o recorde de moedas e "golden sack". Não recomendo |

Os itens 1-8 são o MVP, 9-10 vêm depois. Os itens 11-12 só entram se você decidir aceitar itens que afetam a corrida (ver pergunta 1).

---

## 3. MVP vs versões

| versão | conteúdo | tokens (est.) |
|---|---|---|
| **mínima** | só trajes (itens 1-5), sem prévia do Noel, sem rodapé "comprar" | **~250** |
| **MVP recomendado** | itens 1-8 (trajes e rastros), prévia do traje, rodapé | **~380** |
| + depois | céu aurora (~40), sino (~12, mais 1 sfx), conquista "shopaholic" (~25) | +~80 |
| + gameplay (não recomendado) | gorro consumível (~70, mais 2 slots), ímã (~35) | +~105 |

Orçamento: sobram ~1613 tokens. Com parallax (~200) e relógio (~200), ainda ficam ~1200. O MVP deixa **~830** livres, e a versão mínima ~960.

---

## 4. UX

### Tela (128×128, fonte 4×6, ~32 colunas)

```
+--------------------------------+
| [NOEL]       loja    ● 0001234 |  y=4: prévia 16x16 (traje do item
| [16x16]                 MOEDAS |       selecionado), título, saldo
|                                |
| > classico                ★    |  y=22, linhas de 10 px
|   roupa de elfo           -    |  ★ = equipado
|   roupa de gelo         250    |  -  = comprado
|   roupa sombria         500    |  número = preço (amarelo 9)
|   roupa de ouro        1000    |
|   poeira de neve          ★    |
|   po dourado            150    |
|   po de bala            300    |  y=92: cabem 8 linhas sem scroll
|                                |
|   ❎ comprar/usar  🅾️ voltar     |  y=112, igual às outras telas
+--------------------------------+
```

- Item selecionado em amarelo (10) com `> `, como no menu do título. Os outros em branco (7). O status fica em cinza (6) quando já é seu.
- **Prévia (try-on):** o Noel do topo usa o traje da linha selecionada, mesmo sem ter comprado. É uma vitrine estilo NES e custa ~12 tokens.
- Com mais de 8 itens (fase 2), reaproveite o scroll de `achievements_scene` (`top`, setas ⬆️⬇️ nos cantos).

### Navegação e fluxo

| tecla | ação |
|---|---|
| ⬆️ / ⬇️ | move a seleção, `sfx(7)` (mesmo som do menu) |
| ❎ em item não comprado com saldo | compra **e equipa**, `sfx(9)` (jingle do presente) |
| ❎ em item não comprado sem saldo | nada muda, `sfx(13)` (bipe de aviso da bola de neve; confirmar de ouvido) |
| ❎ em item comprado | equipa (o "clássico" de preço 0 faz o papel de desequipar), `sfx(8)` |
| 🅾️ | volta ao título, `sfx(8)` |

Não há confirmação de compra nem tutorial. Os preços são baixos e o efeito é visível na hora na prévia.

### Título e corrida

- No título entra uma nova opção **"loja / shop"** em 2º lugar, logo depois de "começar". Com 5 opções o `p` do layout vira 68 e as linhas ficam em y=76..108, que ainda cabem.
- O contador "MOEDAS" do título passa a mostrar o **saldo**. A tela da loja mostra o mesmo número.
- Na corrida não há HUD extra: o traje aparece no próprio Noel e o rastro na poeira. O consumível (se existir) mostraria um ícone 8×8 ao lado do HUD, no sprite livre 59.

---

## 5. Dados (cartdata)

| slot | uso | status |
|---|---|---|
| 0-7 | idioma, recordes, total de moedas (4-5), conquistas, corridas | já existe, **não mexer** |
| **8** | bitfield de itens comprados (bit i = `shop_list[i]`, i=1..14) | novo |
| **9** | traje equipado (índice em `shop_list`, 0 = clássico) | novo |
| **10** | rastro equipado (índice, 0 = branco) | novo |
| 11 | céu equipado (fase 2) | reservado |
| 12-13 | estoque de gorros e moedas gastas em consumíveis (só se houver item 11) | reservado |

### Decisão: os slots 4-5 viram "moedas ganhas na vida" e nunca são reduzidos

- **saldo = total(4-5) − soma dos preços dos itens com o bit ligado no slot 8**. Nenhum slot guarda o saldo.
- Uma compra é **um único `dset(8, owned|bit)`**, que é atômico. Não existe estado meio gravado, então não há como "perder" moedas ou ficar com o saldo inconsistente.
- **Conquista "piggy bank" (1000 no total):** o stat `t` continua lendo `total_coins()`, que só cresce. Gastar nunca bloqueia nem atrasa a conquista, e quem já a tem fica com o bit 11 do slot 6 para sempre. A semântica passa a ser "moedas **ganhas**", que é o certo para uma conquista.
- **Limites 16.16:** `wallet()` parte de `h,l = dget(4), dget(5)`, com `l ≤ 9999`, e subtrai os preços de `l`. Com o catálogo somando no máximo ~10000, `l ≥ −10000`. Depois um `while l<0 do l+=10000 h-=1 end` faz o "empréstimo". Nenhum valor passa de ±20000.
- **Pode pagar?** `h>0 or l>=preço`. Se `h ≥ 1` o saldo é ≥ 10000, maior que qualquer preço. Não é preciso montar o número inteiro, que estouraria acima de 32767.
- **Bits:** use `!=0`, não `>0`, porque o bit 15 é o bit de sinal. Limite prático de 14 itens. `shop_list` é **append-only**, como `achievement_list`: a posição é o bit salvo e também o índice equipado.
- **Consumíveis (se um dia existirem)** quebram o "saldo derivado", porque o gasto não cabe no bitfield. Seriam necessários o slot 12 (estoque, limite de 9) e o slot 13 (moedas gastas em consumíveis, limitado a 32767, ~430 compras de 75). É mais um motivo para deixá-los de fora.

---

## 6. Arte

**O MVP não precisa de sprite novo.** O Noel (sprites 64-95, 96/97/112/113) usa 8 = vermelho do traje, 2 = sombra do traje, 7 = branco, 6, f, e, 4 = cinto/botas, 9 e 1. Trocar só 8 e 2 recolore o traje e preserva barba, pele e cinto.

| truque | onde | custo |
|---|---|---|
| `pal(8,a) pal(2,b)` antes do `spr` do Noel, `pal()` depois | `santa.draw` e a prévia da loja | 1 helper `suit()` |
| `dust.clr = cor` (campo de classe; a poeira da bola de neve passa `clr` próprio e não é afetada) | `game_scene.init` | ~17 tokens |
| céu: aplicar `pal(1,x) pal(2,y)` ao repintar o cache do gradiente (0x8000) e ao desenhar as nuvens | `background` | ~40 tokens, fase 2 |
| moedas de prata/chocolate (se quiser): `pal(10,..) pal(9,..) pal(4,..)` no `coin.draw` | opcional | ~12 tokens |

### Espaço livre em `__gfx__` (8×8 totalmente vazios)

- Livres de verdade: **59, 98-101, 105-106, 109-111, 114-116, 121-122, 125-127, 140-143, 156-159, 172-255** (84 contíguos em 172-255; o gfx só tem 88 linhas desenhadas).
- **Não use 60, 61 e 117.** Estão vazios no gfx, mas aparecem no `__map__` como tiles. Desenhar neles muda as fases.
- 128-255 dividem memória com as linhas 32-63 do mapa. Hoje o mapa só usa as linhas 0-31, mas o logo (128-171) já impede crescer o mapa para baixo.
- Arte opcional para a fase 2: gorro como sobreposição de 8×8 (1 sprite em 172, desenhado no topo do Noel com `o`/flip; ~15 tokens) e um ícone de gorro/escudo para o HUD (59).

---

## 7. Plano de código

| arquivo | mudança | tokens (est.) |
|---|---|---|
| `core/utils.lua` | `shop_list` (8 × `split"..."`) | ~18 |
| `core/utils.lua` | `strings.shop`, `strings.buy` | ~10 |
| `core/utils.lua` | `wallet()` → `h,l` com empréstimo | ~48 |
| `core/utils.lua` | `suit(i)`: `pal(8,..) pal(2,..)` se o item for traje | ~34 |
| `main.lua` | `score.gettcoins` passa a usar `wallet()` (fica **menor** que o atual) | ~−5 |
| `scenes/title_scene.lua` | nova opção `{label=strings.shop, call=...}` | ~13 |
| `scenes/shop_scene.lua` (novo) | `update` (navegação, compra, equipar) | ~135 |
| `scenes/shop_scene.lua` | `hud` (título, saldo, prévia, lista, rodapé) | ~130 |
| `entities/santa.lua` | `suit()` antes do `spr`, `pal()` depois | ~4 |
| `scenes/game_scene.lua` | `dust.clr` a partir do slot 10 em `init` | ~17 |
| `game.p8` | `#include scenes/shop_scene.lua` antes de `title_scene` | 0 |
| **total MVP** | | **~380** |

Formato do dado, para mostrar o quanto ele é enxuto:

```lua
-- name en, name pt, price, save slot (9 suit, 10 dust), colour a, colour b
-- append only: the position is the owned bit (slot 8)
shop_list={
	split"classic,classico,0,9,8,2",
	split"elf suit,roupa de elfo,100,9,11,3",
	...
	split"gold dust,po dourado,150,10,10",
}
```

A coluna "slot" é o próprio número do slot de cartdata. Assim, equipar é só `dset(it[4],sel)`, sem `if` por categoria.

### Riscos

- **Armadilha do `_ENV`:** `sel+=1` dentro da cena grava na instância, e isso está certo aqui. `dust.clr=...` grava no campo da classe global, também certo. Mas `speed=` ou `friction=` dentro da loja exigiriam `global.`.
- **`pal()` sem argumentos** reseta tudo, inclusive `palt`. Hoje ninguém depende de paleta persistente (a bola de neve já faz o mesmo), mas o parallax futuro não deve contar com isso.
- **Ordem do `shop_list`:** reordenar troca os itens que os jogadores já compraram. Deixe um comentário "append only".
- **Editar `game.p8` com o PICO-8 aberto:** o editor sobrescreve o arquivo. Adicione o `#include` com o PICO-8 fechado.
- **Verificação:** `pico8 -x` só prova que o cart inicializa, porque não há input no modo headless. A loja exige teste manual. Faça backup do save (`~/Library/Application Support/pico-8/cdata/xmas_nigth_rush_f.p8d`) e, para testar saldo alto, use um `dset(4,1)` temporário.
- **Saldo de saves antigos:** quem tem 3000+ moedas compra o MVP inteiro na primeira visita. É aceitável (ver pergunta 3).

---

## 8. Perguntas para você (com minha recomendação)

1. **Itens que afetam a corrida (gorro/ímã) entram?** Recomendo **não**: só cosméticos. Se um dia quiser o gorro, limite a 1 por corrida, só contra bola de neve, e aceite que os recordes passam a ter "ajuda".
2. **O contador do título mostra saldo ou total ganho na vida?** Recomendo **saldo**. O total ganho continua valendo para a conquista, só não aparece.
3. **Saves antigos compram tudo de cara?** Recomendo **sim**: é a recompensa por moedas que até agora não serviam para nada. A alternativa seria um "marco zero" que gasta slot e tokens.
4. **"Desequipar" via linha "clássico" de preço 0 ou via toggle?** Recomendo a **linha clássico/poeira de neve**: custa menos tokens e não precisa de nenhuma regra explicada.
5. **O céu aurora (2000) vai agora ou junto com o parallax?** Recomendo **depois do parallax**, para que ele recolora as camadas novas também e não tenha que ser refeito.
