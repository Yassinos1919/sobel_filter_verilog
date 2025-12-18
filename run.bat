@echo off
chcp 65001 >nul
cls
echo.
echo ╔══════════════════════════════════════════════════╗
echo ║    MINI-PROJET SOBEL 3x3 - Simulation complète   ║
echo ╚══════════════════════════════════════════════════╝
echo.

python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Python n'est pas dans le PATH
    pause
    exit /b 1
)

iverilog -v >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Icarus Verilog (iverilog) n'est pas dans le PATH
    echo         Installe-le et ajoute le dossier bin dans le PATH
    pause
    exit /b 1
)

echo Compilation + simulation en cours...
python sim.py

echo.
echo ==============================================
echo   Termine ! Resultats :
echo   • resized.png
echo   • result_python.png
echo   • result_verilog.png
echo   • sobel.vcd  (a ouvrir avec GTKWave)
echo ==============================================
echo.
pause