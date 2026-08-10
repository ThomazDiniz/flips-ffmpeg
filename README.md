# FFmpeg mínimo para o Flips

Build Docker de dois binários FFmpeg estáticos e reduzidos ao que o Flips usa —
`ffmpeg.exe` (**Windows x64**) e `ffmpeg` (**Linux x64**), com exatamente o mesmo
conjunto de codecs/filtros: export MP4 (x264 + aac), export WebM (VP9 + Opus),
import de vídeo arbitrário (decode largo: H.264, HEVC, VP8/VP9, AV1, etc.).
Racional completo em [FFMPEG_BUILD_MINIMO.md](FFMPEG_BUILD_MINIMO.md).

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

## O que tem dentro (resumo)

Encoders: `libx264`, `libvpx-vp9`/`vp8`, `libopus`, `aac`, `png`, `pcm_s16le`.
Decoders: amplos para import (H.264, HEVC, VP8/9, AV1, MPEG-4, MJPEG, WMV, GIF,
WebP, AAC, MP3, Opus, Vorbis, FLAC...). Muxers: `mp4/mov`, `webm/matroska`,
`image2`, `wav`. Filtros: `scale, pad, fps, split, palettegen, paletteuse,
adelay, amix, aresample` + efeitos de áudio (`volume, asetrate, acrusher,
lowpass, highpass, aecho`). Sem rede, sem devices, sem ffprobe/ffplay, sem doc.

## Versões fixadas (builds reproduzíveis)

Libs de mídia pinadas por versão no `Dockerfile`:

- FFmpeg **n7.1.1** (tag)
- zlib **1.3.1**, libvpx **1.15.0**, opus **1.5.2** (tarballs por versão)
- x264 no branch **stable** (acompanha o topo do branch; o commit concreto de cada
  build fica registrado em `out\BUILD_INFO.txt`)

Observação: como o x264 usa `stable` (que evolui) e a imagem base (`ubuntu:24.04`)
+ mingw-w64/gcc vêm do apt, o build não é bit-a-bit reproduzível. Para lançar em
conformidade GPL, arquive a fonte exata com `get_sources.bat` a cada release.

## Licença e distribuição (GPL)

Os binários são GPL (por causa do x264) — o Flips já é GPL v3, então não há
conflito. Os textos de licença saem em `out\licenses\` e também ficam junto do
binário no jogo, em `datafiles\ffmpeg\`.

Como o jogo chama o ffmpeg por linha de comando (processo separado), isso é *mera
agregação*: o código do Flips não vira derivado do ffmpeg. A obrigação GPL é só
distribuir as licenças + dar acesso à **fonte correspondente** do binário.

Para publicar em conformidade: publique esta pasta (scripts de build) no repo público
e rode **`get_sources.bat`** para baixar a fonte exata das libs para `sources\`,
commitando-a junto. O arquivo `datafiles\ffmpeg\SOURCE.txt` (que vai no jogo) aponta
o usuário para essa fonte — falta você preencher a URL do repo e um contato nele.
