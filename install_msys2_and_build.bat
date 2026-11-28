@echo off
echo ========================================
echo Script para instalar MSYS2 e compilar scrcpy
echo ========================================
echo.

REM Verificar se MSYS2 já está instalado
if exist "C:\msys64\mingw64.exe" (
    echo MSYS2 ja esta instalado em C:\msys64
    echo.
    echo Abrindo terminal MinGW 64-bit...
    start "" "C:\msys64\mingw64.exe"
    echo.
    echo No terminal que abriu, execute:
    echo   cd C:\acessaAndroidwif\scrcpy
    echo   pacman -S mingw-w64-x86_64-sdl3 mingw-w64-x86_64-ffmpeg mingw-w64-x86_64-libusb mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson
    echo   meson setup build --buildtype=release --strip -Db_lto=true -Dprebuilt_server=server/scrcpy-server
    echo   ninja -C build
    echo.
    pause
    exit /b
)

echo MSYS2 nao encontrado em C:\msys64
echo.
echo Para compilar scrcpy no Windows, voce precisa instalar MSYS2:
echo.
echo 1. Baixe MSYS2 em: https://www.msys2.org/
echo 2. Execute o instalador e instale em C:\msys64
echo 3. Execute este script novamente
echo.
echo Alternativamente, voce pode:
echo - Compilar no Linux via WSL (Windows Subsystem for Linux)
echo - Usar uma VM Linux
echo.
pause
