@echo off
setlocal
cd /d "%~dp0"

echo ============================================
echo  Build minimo do FFmpeg para o Flips
echo  Gera: ffmpeg.exe (Windows) + ffmpeg (Linux)
echo ============================================
echo.

where docker >nul 2>nul
if errorlevel 1 (
    echo [ERRO] Docker nao encontrado. Instale o Docker Desktop e tente de novo.
    exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
    echo [ERRO] Docker nao esta rodando. Abra o Docker Desktop e tente de novo.
    exit /b 1
)

echo Compilando... (primeira vez demora ~15-30 min; depois o cache acelera)
echo Saida espelhada em build.log
echo.

powershell -NoProfile -Command "docker build --progress=plain --target export --output type=local,dest=out . 2>&1 | Tee-Object -FilePath build.log; exit $LASTEXITCODE"
if errorlevel 1 (
    echo.
    echo [ERRO] Build falhou. Veja as mensagens acima.
    exit /b 1
)

echo.
echo ============================================
echo  BUILD OK
echo ============================================
for %%F in ("out\ffmpeg.exe") do echo ffmpeg.exe (Windows): %%~zF bytes
for %%F in ("out\ffmpeg")     do echo ffmpeg     (Linux):   %%~zF bytes
echo.
echo Dependencias de DLL do ffmpeg.exe (devem ser so DLLs de sistema do Windows):
type out\dll-deps.txt
echo.
echo Proximo passo: rode test.bat para validar os comandos reais do jogo (Windows).
endlocal
