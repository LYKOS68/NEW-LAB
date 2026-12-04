<#
.SYNOPSIS
    Synchronisiert den gesamten Root-Ordner 1:1 mit dem Remote-Repository auf GitHub.
.DESCRIPTION
    Ermittelt automatisch das Git-Root-Verzeichnis (egal wo dieses Skript im Repository liegt),
    staged alle neuen, veraenderten und geloeschten Dateien (git add -A),
    erstellt einen Commit mit Zeitstempel oder uebergebener Nachricht,
    zieht eventuelle Aenderungen per Rebase und pusht den aktuellen Branch.
.PARAMETER Message
    Optionale Commit-Nachricht. Wenn weggelassen, wird ein automatischer Zeitstempel verwendet.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string]$Message = ""
)

$ErrorActionPreference = "Stop"

# Wechsle zunaechst in das Verzeichnis des Skripts
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

# Ermittle automatisch das tatsaechliche Git-Root-Verzeichnis (egal wie tief das Skript liegt)
$gitRootRaw = git rev-parse --show-toplevel 2>$null
if (-not $gitRootRaw -or $LASTEXITCODE -ne 0) {
    Write-Host "`n[FEHLER] Kein Git-Repository gefunden (weder hier noch in uebergeordneten Ordnern)!" -ForegroundColor Red
    exit 1
}

$rootDir = (Resolve-Path $gitRootRaw.Trim()).Path
Set-Location $rootDir

Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "   GitHub 1:1 Synchronisation & Push" -ForegroundColor Cyan
Write-Host "   Root-Ordner: $rootDir" -ForegroundColor DarkGray
Write-Host "   Skript-Pfad: $scriptDir" -ForegroundColor DarkGray
Write-Host "======================================================" -ForegroundColor Cyan

# 1. Aktuellen Branch ermitteln
$currentBranch = (git branch --show-current).Trim()
if (-not $currentBranch) {
    $currentBranch = "main"
}
Write-Host "Aktueller Branch: $currentBranch" -ForegroundColor Yellow

# 2. 1:1 alle lokalen Aenderungen im gesamten Root-Ordner erfassen (Neu, Modifiziert, Geloescht)
Write-Host "`n1. Erfasse alle Aenderungen im Root-Ordner (git add -A)..." -ForegroundColor Yellow
git add -A

# 3. Pruefen, ob Staging Aenderungen enthaelt
$hasStagedChanges = (git status --porcelain)
if ($hasStagedChanges) {
    if ([string]::IsNullOrWhiteSpace($Message)) {
        $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        $Message = "Sync: $timestamp"
    }
    Write-Host "2. Committe Aenderungen: `"$Message`"..." -ForegroundColor Yellow
    git commit -m "$Message"
} else {
    Write-Host "2. Keine lokalen Aenderungen zum Committen vorhanden." -ForegroundColor Green
}

# 4. Remote-Aenderungen einholen (rebase verhindert unnoetige Merge-Commits)
Write-Host "`n3. Synchronisiere mit origin/$currentBranch (git pull --rebase)..." -ForegroundColor Yellow
git pull --rebase origin $currentBranch
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[FEHLER] Pull / Rebase fehlgeschlagen. Bitte manuell ueberpruefen." -ForegroundColor Red
    exit $LASTEXITCODE
}

# 5. Push zu GitHub
Write-Host "`n4. Pushe 1:1 zu GitHub (origin/$currentBranch)..." -ForegroundColor Yellow
git push origin $currentBranch
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[FEHLER] Push zu GitHub ist fehlgeschlagen!" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "`n======================================================" -ForegroundColor Green
Write-Host "   Erfolgreich! Root-Ordner ist 1:1 auf GitHub gepusht." -ForegroundColor Green
Write-Host "======================================================" -ForegroundColor Green
