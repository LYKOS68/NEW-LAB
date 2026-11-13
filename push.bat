@echo off
setlocal enabledelayedexpansion

:: Wechsle direkt in den Root-Ordner (Ort dieses Skripts)
cd /d "%~dp0"

echo ======================================================
echo   GitHub 1:1 Synchronisation & Push
echo   Zielordner: %CD%
echo ======================================================
echo.

:: Pruefen, ob ein Git-Repository existiert
if not exist ".git" (
    echo [FEHLER] Kein Git-Repository (.git) in diesem Verzeichnis gefunden!
    echo Bitte stelle sicher, dass dieses Skript im Root-Ordner liegt.
    pause
    exit /b 1
)

:: Aktuellen Branch ermitteln
for /f "tokens=*" %%b in ('git branch --show-current 2^>nul') do set CURRENT_BRANCH=%%b
if "%CURRENT_BRANCH%"=="" set CURRENT_BRANCH=main
echo Aktueller Branch: %CURRENT_BRANCH%

:: Alle Aenderungen inkl. neuer und geloeschter Dateien stagen (1:1)
echo.
echo 1. Erfasse alle Aenderungen (git add -A)...
git add -A

:: Pruefen, ob Aenderungen zum Committen vorhanden sind
git diff --cached --quiet
set HAS_CHANGES=%ERRORLEVEL%

if %HAS_CHANGES% neq 0 (
    set MSG=%*
    if "!MSG!"=="" (
        for /f "tokens=2 delims==" %%i in ('wmic os get localdatetime /value 2^>nul') do set DT=%%i
        if defined DT (
            set MSG=Sync: !DT:~0,4!-!DT:~4,2!-!DT:~6,2! !DT:~8,2!:!DT:~10,2!:!DT:~12,2!
        ) else (
            set MSG=Sync: %date% %time%
        )
    )
    echo 2. Committe Aenderungen: "!MSG!"
    git commit -m "!MSG!"
) else (
    echo 2. Keine neuen lokalen Aenderungen zum Committen.
)

:: Aktuellen Stand von GitHub abrufen (mit Rebase)
echo.
echo 3. Synchronisiere mit origin/%CURRENT_BRANCH% (pull --rebase)...
git pull --rebase origin %CURRENT_BRANCH%
if %ERRORLEVEL% neq 0 (
    echo.
    echo [WARNUNG] Pull / Rebase ist fehlgeschlagen. Bitte pruefe 'git status'.
    pause
    exit /b 1
)

:: 1:1 Push zu GitHub
echo.
echo 4. Pushe 1:1 zu GitHub (origin/%CURRENT_BRANCH%)...
git push origin %CURRENT_BRANCH%
if %ERRORLEVEL% neq 0 (
    echo.
    echo [FEHLER] Push auf GitHub fehlgeschlagen!
    pause
    exit /b 1
)

echo.
echo ======================================================
echo   Erfolgreich! Root-Ordner ist 1:1 auf GitHub gepusht.
echo ======================================================
echo.
timeout /t 3 >nul 2>&1
