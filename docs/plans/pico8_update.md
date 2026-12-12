# PICO-8: atualização

Resultado: instalado 0.2.6b; mais recente 0.2.7 (ago/2025). Está desatualizado, mas só por uma versão menor.

1. Versão instalada: 0.2.6b (Info.plist CFBundleShortVersionString, `strings` no binário e log.txt "version 0.2.6b"). Binário de fev/2024. O game.p8 está em "version 41" (formato de cart da 0.2.6b).
2. Versão mais recente: 0.2.7 (botão de download em lexaloffle.com/pico-8.php e pico-8_changelog.txt). Data ~16/08/2025 (devlog do itch.io; confirmação parcial).
3. Como atualizar no macOS:
   1. Faça backup: copie /Applications/PICO-8.app para ~/PICO-8-0.2.6b.app (ou renomeie). Opcional: copie ~/Library/Application Support/pico-8 (carts, cdata, config.txt).
   2. Baixe a build de Mac em lexaloffle.com/pico-8.php (login Lexaloffle; a chave vem da compra no itch.io ou Humble, e a conta dá acesso às atualizações). Não baixei nada.
   3. Feche o PICO-8, arraste o novo PICO-8.app para /Applications substituindo o antigo.
   4. Se o Gatekeeper reclamar: botão direito > Abrir, ou `xattr -dr com.apple.quarantine /Applications/PICO-8.app`.
   5. Teste: `/Applications/PICO-8.app/Contents/MacOS/pico8 -run game.p8` (ou -x em background ~15s).
   - Preservado: carts, cdata (saves/cartdata, inclusive "xmas_nigth_rush_f"), config.txt e bbs ficam em ~/Library/Application Support/pico-8, fora do .app; não são tocados ao trocar o app.
   - Gotcha de formato: após salvar o game.p8 na 0.2.7, o cart pode ganhar "version" maior e a 0.2.6b pode não abrir (a 0.2.7 tem `accept_future 1` no config.txt só para carts de versões futuras). Se mais alguém/CI usar a 0.2.6b, mantenha o backup. Não confirmei se o número de versão do formato mudou na 0.2.7.
4. Mudanças da 0.2.6b -> 0.2.7 relevantes ao projeto:
   - `sfx(n)` agora retorna o canal usado; `cartdata()` pode alternar até 4 ids (o save atual continua funcionando); correção de `dset()` não persistido no run() se mudado várias vezes no último segundo (útil para saves de recorde).
   - Correções no editor de sfx/música (waveform instruments, prévia, copiar sfx com Ctrl-C), sem mudança no motor de música.
   - Novos: rrect/rrectfill, texto com contorno/sublinhado (\^o, \^u), `coresume` corrigido.
   - Tokens: nenhuma mudança listada (limite de 8192 igual).
   - Export: multicart até 32 carts, serial 512k; Mac usa libcurl estático. Nada específico sobre web player/itch.io além disso (re-exporte o HTML com a nova versão para usar o player atualizado).
   - Patch de segurança para carts não confiáveis rodados localmente (vale atualizar por isso); foco em handhelds.
   - Splore: navegador de carts em cache, `boot_to_splore`.
Limitações: data exata e notas completas do post da 0.2.7 (itch devlog retornou 403) não verificadas.
