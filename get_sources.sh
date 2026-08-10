#!/bin/bash
# ============================================================================
# Baixa a FONTE EXATA (versoes/commit fixados) usada pelo Dockerfile.
# Cumpre a GPL: "source correspondente" do ffmpeg.exe / ffmpeg.
# Gera sources/ com os 5 tarballs pinados.
# ============================================================================
set -e
cd "$(dirname "$0")"
mkdir -p sources
curl -fL --retry 5 -o sources/ffmpeg-n7.1.1.tar.gz https://github.com/FFmpeg/FFmpeg/archive/refs/tags/n7.1.1.tar.gz
curl -fL --retry 5 -o sources/x264-stable.tar.gz   https://codeload.github.com/mirror/x264/tar.gz/refs/heads/stable
curl -fL --retry 5 -o sources/libvpx-1.15.0.tar.gz https://github.com/webmproject/libvpx/archive/refs/tags/v1.15.0.tar.gz
curl -fL --retry 5 -o sources/opus-1.5.2.tar.gz    https://github.com/xiph/opus/releases/download/v1.5.2/opus-1.5.2.tar.gz
curl -fL --retry 5 -o sources/zlib-1.3.1.tar.gz    https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz
echo "OK. sources/:"; ls -1 sources
