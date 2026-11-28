@echo off
echo ========================================
echo Download e Instalacao Automatica do MSYS2
echo ========================================
echo.

REM Criar diretório temporário
set TEMP_DIR=%TEMP%\msys2_install
if exist %TEMP_DIR% rmdir /s /q %TEMP_DIR%
mkdir %TEMP_DIR%

echo Baixando MSYS2...
echo.

REM Baixar MSYS2 installer
powershell -Command "Invoke-WebRequest -Uri 'https://github.com/msys2/msys2-installer/releases/download/2024-01-13/msys2-x86_64-20240113.exe' -OutFile '%TEMP_DIR%\msys2-installer.exe'"

if not exist "%TEMP_DIR%\msys2-installer.exe" (
    echo ERRO: Falha ao baixar MSYS2
    echo.
    echo Por favor, baixe manualmente em: https://www.msys2.org/
    pause
    exit /b 1
)

echo Download concluido!
echo.
echo O instalador foi baixado para: %TEMP_DIR%\msys2-installer.exe
echo.
echo Abrindo instalador...
echo.
echo IMPORTANTE: Durante a instalacao:
echo 1. Clique em "Install"
echo 2. Aceite o local padrao (C:\msys64) ou escolha C:\msys64
echo 3. Aguarde a instalacao completar
echo 4. Clique em "Finish"
echo.

REM Abrir instalador manualmente
start "" "%TEMP_DIR%\msys2-installer.exe"

echo.
echo Apos a instalacao completar, execute:
echo   build_release_windows.bat
echo.
pause
