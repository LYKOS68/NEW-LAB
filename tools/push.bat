@echo off
setlocal enabledelayedexpansion

:: Zunaechst in das Verzeichnis dieses Skripts wechseln
cd /d "%~dp0"

:: Ermittle das Git-Root-Verzeichnis (egal wie tief das Skript im Repository liegt)
for /f "tokens=*" %%i in ('git rev-parse --show-toplevel 2^>nul') do set GIT_ROOT=%%i

if "%GIT_ROOT%"=="" (
    echo [FEHLER] Kein Git-Repository gefunden (weder hier noch in uebergeordneten Ordnern)!
    pause
    exit /b 1
)

:: In das Root-Verzeichnis wechseln (damit git add -A wirklich den gesamten Root erfasst)
cd /d "%GIT_ROOT%"

echo ======================================================
echo   GitHub 1:1 Synchronisation & Push
echo   Root-Ordner: %CD%
echo   Skript-Pfad: %~dp0
echo ======================================================
echo.

:: Aktuellen Branch ermitteln
for /f "tokens=*" %%b in ('git branch --show-current 2^>nul') do set CURRENT_BRANCH=%%b
if "%CURRENT_BRANCH%"=="" set CURRENT_BRANCH=main
echo Aktueller Branch: %CURRENT_BRANCH%

:: Getrackte Dateien, die laut .gitignore ignoriert werden sollen, aus dem Index nehmen
:: (bleiben lokal erhalten, werden aber nicht mehr gepusht)
echo.
echo 1. Pruefe getrackte Dateien gegen .gitignore...
for /f "usebackq delims=" %%f in (`git ls-files -ci --exclude-standard`) do (
    echo    - %%f wird nicht mehr gepusht ^(bleibt lokal^).
    git rm --cached --quiet -- "%%f"
)

:: Alle uebrigen Aenderungen im gesamten Repository 1:1 erfassen (Neu, Modifiziert, Geloescht)
echo.
echo 2. Erfasse alle Aenderungen im Root-Ordner (git add -A)...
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
    echo 3. Committe Aenderungen: "!MSG!"
    git commit -m "!MSG!"
) else (
    echo 3. Keine neuen lokalen Aenderungen zum Committen.
)

:: Aktuellen Stand von GitHub abrufen (mit Rebase)
echo.
echo 4. Synchronisiere mit origin/%CURRENT_BRANCH% (pull --rebase)...
git pull --rebase origin %CURRENT_BRANCH%
if %ERRORLEVEL% neq 0 (
    echo.
    echo [WARNUNG] Pull / Rebase fehlgeschlagen. Bitte pruefe 'git status'.
    pause
    exit /b 1
)

:: 1:1 Push zu GitHub
echo.
echo 5. Pushe 1:1 zu GitHub (origin/%CURRENT_BRANCH%)...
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
