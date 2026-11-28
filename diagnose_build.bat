@echo off
echo ========================================
echo Diagnóstico do build scrcpy
echo ========================================
echo.

echo Verificando ferramentas de build...
C:\msys64\mingw64.exe -defterm -here -c "ls /mingw64/bin/make.exe /mingw64/bin/gcc.exe /mingw64/bin/pkg-config.exe /mingw64/bin/meson.exe /mingw64/bin/ninja.exe" > tools_check.txt 2>&1
type tools_check.txt
echo.

echo Instalando ferramentas de build...
C:\msys64\mingw64.exe -defterm -here -c "pacman -S --noconfirm mingw-w64-x86_64-make mingw-w64-x86_64-gcc mingw-w64-x86_64-pkg-config mingw-w64-x86_64-meson mingw-w64-x86_64-ninja" > pacman_install.txt 2>&1
type pacman_install.txt
echo.

echo Verificando novamente...
C:\msys64\mingw64.exe -defterm -here -c "ls /mingw64/bin/make.exe /mingw64/bin/gcc.exe /mingw64/bin/pkg-config.exe /mingw64/bin/meson.exe /mingw64/bin/ninja.exe" > tools_check2.txt 2>&1
type tools_check2.txt
echo.

pause
