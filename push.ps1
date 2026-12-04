<#
.SYNOPSIS
    Ersetzt den GitHub-Branch "edgar" vollstaendig durch den aktuellen lokalen Root-Ordner.
.DESCRIPTION
    Ermittelt automatisch das Git-Root-Verzeichnis (egal wo dieses Skript im Repository liegt),
    staged alle neuen, veraenderten und geloeschten Dateien (git add -A),
    erstellt einen Commit mit Zeitstempel oder uebergebener Nachricht und
    pusht den aktuellen lokalen Stand per Force auf den Remote-Branch "edgar".
    Der Remote-Branch wird dabei komplett durch die lokalen Daten ersetzt:
    kein Pull, kein Rebase, kein Merge. Dateien, die nur auf "edgar" existieren,
    werden dadurch entfernt. Dateien, die per .gitignore ausgeschlossen sind
    (z. B. anzeigen.jsonl, *.exe), bleiben lokal und werden nicht gepusht.
.PARAMETER Message
    Optionale Commit-Nachricht. Wenn weggelassen, wird ein automatischer Zeitstempel verwendet.
.NOTES
    Der Force-Push ueberschreibt die Historie von "edgar" auf GitHub unwiderruflich.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string]$Message = ""
)

$ErrorActionPreference = "Stop"

# Ziel-Branch auf GitHub, der 1:1 durch den lokalen Stand ersetzt wird
$targetBranch = "edgar"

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
Write-Host "   GitHub: Root-Ordner ersetzt Branch '$targetBranch'" -ForegroundColor Cyan
Write-Host "   Root-Ordner: $rootDir" -ForegroundColor DarkGray
Write-Host "   Skript-Pfad: $scriptDir" -ForegroundColor DarkGray
Write-Host "======================================================" -ForegroundColor Cyan

# 1. Aktuellen lokalen Branch nur zur Anzeige ermitteln
$currentBranch = (git branch --show-current).Trim()
if (-not $currentBranch) {
    $currentBranch = "(detached HEAD)"
}
Write-Host "Aktueller lokaler Branch: $currentBranch" -ForegroundColor Yellow
Write-Host "Ziel auf GitHub: origin/$targetBranch (wird vollstaendig ersetzt)" -ForegroundColor Yellow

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
    if ($LASTEXITCODE -ne 0) {
        Write-Host "`n[FEHLER] Commit fehlgeschlagen (z. B. git user.name/user.email nicht gesetzt). Nichts gepusht." -ForegroundColor Red
        exit $LASTEXITCODE
    }
} else {
    Write-Host "2. Keine lokalen Aenderungen zum Committen vorhanden." -ForegroundColor Green
}

# 4. Lokalen Stand per Force auf den Ziel-Branch pushen (Remote-Branch wird komplett ersetzt)
Write-Host "`n3. Ersetze origin/$targetBranch durch den lokalen Stand (git push --force)..." -ForegroundColor Yellow
git push --force origin "HEAD:refs/heads/$targetBranch"
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n[FEHLER] Force-Push auf origin/$targetBranch ist fehlgeschlagen!" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "`n======================================================" -ForegroundColor Green
Write-Host "   Erfolgreich! origin/$targetBranch entspricht jetzt 1:1 dem lokalen Root-Ordner." -ForegroundColor Green
Write-Host "======================================================" -ForegroundColor Green
