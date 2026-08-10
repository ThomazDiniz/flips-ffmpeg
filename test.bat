@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

if not exist "out\ffmpeg.exe" (
    echo [ERRO] out\ffmpeg.exe nao existe. Rode build.bat primeiro.
    exit /b 1
)
if not exist "out\test-assets\sample.mp4" (
    echo [ERRO] Assets de teste nao encontrados. Rode build.bat primeiro.
    exit /b 1
)

cd out\test-assets
set FF=..\ffmpeg.exe
set FAIL=0

del /q out.mp4 out.webm snd.wav imp_*.png hevc_*.png webm_*.png 2>nul

echo.
echo [1/5] EXPORT MP4 (PNG+WAV - x264+aac, adelay/amix) — caminho 1a do jogo
%FF% -y -v error -framerate 12 -i f%%05d.png -i beep.wav -filter_complex "[1:a]adelay=200|200[a0];[a0]amix=inputs=1:normalize=0[mix]" -map 0:v -map "[mix]" -c:a aac -b:a 192k -c:v libx264 -pix_fmt yuv420p out.mp4
if not exist out.mp4 ( echo    FALHOU & set FAIL=1 ) else ( echo    OK )

echo.
echo [2/5] IMPORT MP4 - frames PNG com paleta + WAV — caminho 1b do jogo
%FF% -y -v error -i sample.mp4 -filter_complex "[0:v]fps=12,scale=256:192:force_original_aspect_ratio=decrease,pad=256:192:(ow-iw)/2:(oh-ih)/2:white,split[a][b];[a]palettegen=max_colors=16[p];[b][p]paletteuse=dither=bayer[out]" -map "[out]" -frames:v 24 -start_number 0 imp_%%05d_02.png
%FF% -y -v error -i sample.mp4 -vn -t 3 snd.wav
if not exist imp_00000_02.png ( echo    FALHOU: frames & set FAIL=1 ) else if not exist snd.wav ( echo    FALHOU: wav & set FAIL=1 ) else ( echo    OK )

echo.
echo [3/5] IMPORT HEVC .mov (video de iPhone)
%FF% -y -v error -i sample_hevc.mov -filter_complex "[0:v]fps=12,scale=256:192:force_original_aspect_ratio=decrease,pad=256:192:(ow-iw)/2:(oh-ih)/2:white,split[a][b];[a]palettegen=max_colors=16[p];[b][p]paletteuse=dither=bayer[out]" -map "[out]" -frames:v 12 -start_number 0 hevc_%%05d.png
if not exist hevc_00000.png ( echo    FALHOU & set FAIL=1 ) else ( echo    OK )

echo.
echo [4/5] IMPORT VP9 .webm (video da web)
%FF% -y -v error -i sample_vp9.webm -filter_complex "[0:v]fps=12,scale=256:192:force_original_aspect_ratio=decrease,pad=256:192:(ow-iw)/2:(oh-ih)/2:white,split[a][b];[a]palettegen=max_colors=16[p];[b][p]paletteuse=dither=bayer[out]" -map "[out]" -frames:v 12 -start_number 0 webm_%%05d.png
if not exist webm_00000.png ( echo    FALHOU & set FAIL=1 ) else ( echo    OK )

echo.
echo [5/6] EXPORT WEBM (VP9+Opus) — export planejado
%FF% -y -v error -framerate 12 -i f%%05d.png -i beep.wav -c:v libvpx-vp9 -b:v 0 -crf 30 -pix_fmt yuv420p -c:a libopus -b:a 128k out.webm
if not exist out.webm ( echo    FALHOU & set FAIL=1 ) else ( echo    OK )

echo.
echo [6/6] EXPORT com EFEITOS DE SOM (volume/asetrate/acrusher/lowpass/highpass/aecho)
del /q out_fx.mp4 2>nul
%FF% -y -v error -framerate 12 -i f%%05d.png -i beep.wav -filter_complex "[1:a]volume=0.8,aresample=48000,asetrate=52800,aresample=48000,highpass=f=300,lowpass=f=6000,acrusher=bits=8:samples=4:mode=log,aecho=0.8:0.9:60^|120:0.4^|0.3[a0];[a0]amix=inputs=1:normalize=0[mix]" -map 0:v -map "[mix]" -c:a aac -b:a 192k -c:v libx264 -pix_fmt yuv420p out_fx.mp4
if not exist out_fx.mp4 ( echo    FALHOU - faltou algum filtro de audio no build & set FAIL=1 ) else ( echo    OK )

echo.
echo ============================================
if "%FAIL%"=="1" (
    echo  RESULTADO: ALGUM TESTE FALHOU — nao troque o binario no jogo ainda.
    exit /b 1
)
echo  RESULTADO: TODOS OS TESTES PASSARAM
echo  Confira out.mp4 e out.webm num player (video E audio).
echo  Depois copie out\ffmpeg.exe por cima do ffmpeg.exe em datafiles\ do Flips.
echo ============================================
endlocal
