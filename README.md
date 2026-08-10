# FFmpeg mínimo para o Flips

Build Docker de dois binários FFmpeg estáticos e reduzidos ao que o Flips usa —
`ffmpeg.exe` (**Windows x64**) e `ffmpeg` (**Linux x64**).

## Como usar

Pré-requisito: Docker Desktop instalado e rodando.

1. `build.bat` — compila tudo dentro do Docker e extrai para `out\`:
   - `out\ffmpeg.exe` — binário Windows x64 (estático, só DLLs de sistema)
   - `out\ffmpeg` — binário Linux x64 (libs estáticas; glibc dinâmico)
   - `out\test-assets\` — vídeos/frames de teste gerados no build
   - `out\dll-deps.txt` — DLLs que o exe usa (só de sistema)
   - `out\licenses\` — textos de licença p/ distribuição
   - `out\BUILD_INFO.txt` / `out\BUILD_INFO_LINUX.txt` — versões e tamanhos
2. `test.bat` — roda os 6 testes que replicam os comandos reais do jogo, no
   Windows (export MP4, import MP4/HEVC/WebM, export WebM, export com efeitos).
3. Se tudo passar: abra `out\test-assets\out.mp4` e `out.webm` num player para
   conferir vídeo e áudio, depois copie `out\ffmpeg.exe` (e/ou `out\ffmpeg` no
   Linux) por cima do binário em `datafiles\ffmpeg\` do projeto Flips.

A primeira build demora ~20–40 min (compila as libs duas vezes — uma p/ Windows,
outra p/ Linux — e o FFmpeg). As seguintes usam o cache do Docker e são rápidas.
