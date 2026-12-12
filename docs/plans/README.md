# Planos e decisões

Estado em 12/12/2026 (master `251f4f7`). Os arquivos desta pasta são planos e pesquisas, não código.

## Já no jogo
- Buffer de pulo (#12), conquistas com tela e som de assinatura (#13), 4 chunks de alta velocidade (#14).
- Bola de neve que mira + rajadas acima de 2.0 (#15), poste de recorde (#16).

## Em espera (decidir numa próxima sessão)
| Ideia | Arquivo | Situação |
|---|---|---|
| Moedas e presentes no mapa (libera ~820 tokens, ~5-6 h) | `map_markers.md` (+ `map_markers_tools/`) | Plano pronto; fazer antes das features grandes |
| Loja de cosméticos | `shop.md` | Em espera; dúvida sobre roupas vs paleta |
| Cartas ao Noel (missões) | `expansion_research.md` | Depois |
| Trenó (veículo em onda, controlado com ❎) | `expansion_research.md`, `buttons_analysis.md` | Desejo antigo do dono; depende de espaço |
| Relógio da noite | — | Dono ainda pensando |
| Trilha completa | — | Por último |
| Atualizar PICO-8 0.2.6b → 0.2.7 | `pico8_update.md` | Manual, do dono |

## Decidido não fazer
- Parallax de fundo: a câmera vertical e os buracos deixam silhuetas flutuando.
- Usar ⬆️/⬇️/🅾️ na corrida: o jogo continua com um botão só (`buttons_analysis.md`).
- Tutorial, prompt de início ou retry mais rápido: mantém o clima NES.
- Placar unificado, mudanças de menu/game over, canais de som.

## Referência
Jetpack Joyride é a referência de gameplay (mecânicas, não arte ou nomes).

## To-do (sem plano ainda)
- [ ] Lib de conquistas reutilizável para outros projetos PICO-8, extraída deste jogo (lista, checagem, save em bits, toast, tela de lista). Modelo: https://github.com/kevinthompson/highscore-p8 do Kevin Thompson, o YouTuber que o dono acompanhava (arquivo base + toast + lista opcionais).
