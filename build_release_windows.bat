@echo off
echo ========================================
echo Script para gerar release Windows do scrcpy
echo ========================================
echo.

REM Verificar se MSYS2 está instalado
if not exist "C:\msys64\mingw64.exe" (
    echo ERRO: MSYS2 nao encontrado em C:\msys64
    echo.
    echo Por favor, instale MSYS2 em: https://www.msys2.org/
    echo.
    pause
    exit /b 1
)

echo MSYS2 encontrado. Iniciando build...
echo.

REM Criar diretório de build
if exist build rmdir /s /q build
if exist build-win64 rmdir /s /q build-win64

REM Executar build via MSYS2 (compilando dependências do zero)
C:\msys64\mingw64.exe -defterm -here -c "cd C:\acessaAndroidwif\scrcpy && pacman -S --needed --noconfirm mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson mingw-w64-x86_64-ninja mingw-w64-x86_64-python mingw-w64-x86_64-yasm mingw-w64-x86_64-nasm git mingw-w64-x86_64-autoconf mingw-w64-x86_64-automake mingw-w64-x86_64-libtool && bash build_msys2.sh"

if errorlevel 1 (
    echo.
    echo ERRO: Build falhou!
    pause
    exit /b 1
)

echo.
echo Build concluido com sucesso!
echo.
echo Criando diretorio de release...
mkdir build-win64
mkdir build-win64\scrcpy-win64-v5.0.1

REM Copiar executavel
copy build\app\scrcpy.exe build-win64\scrcpy-win64-v5.0.1\

REM Copiar arquivos de dados
copy app\data\scrcpy-noconsole.vbs build-win64\scrcpy-win64-v5.0.1\
copy app\data\scrcpy.png build-win64\scrcpy-win64-v5.0.1\
copy app\data\disconnected.png build-win64\scrcpy-win64-v5.0.1\
copy app\data\open_a_terminal_here.bat build-win64\scrcpy-win64-v5.0.1\
copy LICENSE build-win64\scrcpy-win64-v5.0.1\LICENSE.txt
copy README.md build-win64\scrcpy-win64-v5.0.1\

REM Copiar DLLs do MSYS2
copy C:\msys64\mingw64\bin\SDL3.dll build-win64\scrcpy-win64-v5.0.1\
copy C:\msys64\mingw64\bin\avcodec-*.dll build-win64\scrcpy-win64-v5.0.1\
copy C:\msys64\mingw64\bin\avformat-*.dll build-win64\scrcpy-win64-v5.0.1\
copy C:\msys64\mingw64\bin\avutil-*.dll build-win64\scrcpy-win64-v5.0.1\
copy C:\msys64\mingw64\bin\swresample-*.dll build-win64\scrcpy-win64-v5.0.1\
copy C:\msys64\mingw64\bin\libusb-1.0.dll build-win64\scrcpy-win64-v5.0.1\

REM Copiar servidor
copy server\scrcpy-server build-win64\scrcpy-win64-v5.0.1\

REM Copiar ADB (se existir no projeto ou usar do sistema)
if exist "C:\acessaAndroidwif\scrcpy-win64-v5.0\scrcpy-win64-v5.0\adb.exe" (
    copy "C:\acessaAndroidwif\scrcpy-win64-v5.0\scrcpy-win64-v5.0\adb.exe" build-win64\scrcpy-win64-v5.0.1\
    copy "C:\acessaAndroidwif\scrcpy-win64-v5.0\scrcpy-win64-v5.0\AdbWinApi.dll" build-win64\scrcpy-win64-v5.0.1\
    copy "C:\acessaAndroidwif\scrcpy-win64-v5.0\scrcpy-win64-v5.0\AdbWinUsbApi.dll" build-win64\scrcpy-win64-v5.0.1\
)

echo.
echo ========================================
echo Release gerado em: build-win64\scrcpy-win64-v5.0.1\
echo ========================================
echo.
pause
