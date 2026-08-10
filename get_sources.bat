@echo off
setlocal
cd /d "%~dp0"

REM ============================================================================
REM Baixa a FONTE EXATA (versoes/commit fixados) usada pelo Dockerfile.
REM Serve para cumprir a GPL: "source correspondente" do ffmpeg.exe/ffmpeg.
REM Gera a pasta sources\ com os 5 tarballs pinados.
REM ============================================================================

set DEST=sources
if not exist "%DEST%" mkdir "%DEST%"

echo Baixando fontes fixadas para %DEST%\ ...
echo.

curl -fL --retry 5 -o "%DEST%\ffmpeg-n7.1.1.tar.gz"  https://github.com/FFmpeg/FFmpeg/archive/refs/tags/n7.1.1.tar.gz
curl -fL --retry 5 -o "%DEST%\x264-stable.tar.gz"    https://codeload.github.com/mirror/x264/tar.gz/refs/heads/stable
curl -fL --retry 5 -o "%DEST%\libvpx-1.15.0.tar.gz"  https://github.com/webmproject/libvpx/archive/refs/tags/v1.15.0.tar.gz
curl -fL --retry 5 -o "%DEST%\opus-1.5.2.tar.gz"     https://github.com/xiph/opus/releases/download/v1.5.2/opus-1.5.2.tar.gz
curl -fL --retry 5 -o "%DEST%\zlib-1.3.1.tar.gz"     https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz

echo.
echo Pronto. Conteudo de %DEST%\:
dir /b "%DEST%"
echo.
echo Esses tarballs + Dockerfile + build.bat = "source correspondente" completo.
endlocal
