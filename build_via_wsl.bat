@echo off
echo ========================================
echo Building scrcpy via WSL (Ubuntu)
echo ========================================
echo.

echo Starting WSL Ubuntu and running build script...
wsl -d Ubuntu -e bash /mnt/c/acessaAndroidwif/scrcpy/build_wsl.sh

if errorlevel 1 (
    echo.
    echo ERRO: Build falhou no WSL!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Build concluído!
echo Release deve estar em: dist/scrcpy-win64-v5.0.1/
echo ========================================
echo.
pause
