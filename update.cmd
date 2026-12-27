<# :
@echo off
set "SCRIPT=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (Get-Content -LiteralPath $env:SCRIPT -Raw -Encoding UTF8)"
pause
exit /b
#>
# Mise à jour de Dépensio (Docker Compose) : sauvegarde, git pull, reconstruction.
# Usage : placer ce fichier à la racine du dossier depensio, puis double-cliquer.

$racine = Split-Path -Parent $env:SCRIPT
Set-Location -LiteralPath $racine
$Sauvegardes = Join-Path (Split-Path -Parent $racine) "depensio-sauvegardes"
$arrete = $false

function Etape($t) { Write-Host "`n== $t" -ForegroundColor Cyan }
function Echec($t) {
    Write-Host "`nÉCHEC : $t" -ForegroundColor Red
    if ($script:arrete) {
        Write-Host "Redémarrage des conteneurs existants..."
        docker compose start
    }
    exit 1
}
function Verifier($t) { if ($LASTEXITCODE -ne 0) { Echec $t } }

Etape "Vérifications"
foreach ($c in "git", "docker") {
    if (-not (Get-Command $c -ErrorAction SilentlyContinue)) { Echec "$c n'est pas installé." }
}
if (-not (Test-Path ".git") -or -not (Test-Path "docker-compose.yml")) { Echec "Ce dossier n'est pas un dépôt Dépensio." }
docker info --format "{{.ServerVersion}}"
Verifier "Docker ne répond pas. Lancez Docker Desktop puis recommencez."
$modifs = git status --porcelain --untracked-files=no
Verifier "git status a échoué."
if ($modifs) {
    $modifs
    Echec "Des fichiers ont été modifiés sur ce PC. Rien n'a été changé."
}

Etape "Recherche d'une nouvelle version"
git fetch --tags
Verifier "Impossible de joindre GitHub."
$nombre = git rev-list --count "HEAD..@{u}"
Verifier "Impossible de comparer avec GitHub."
if ([int]$nombre -eq 0) {
    Write-Host "Dépensio est déjà à jour." -ForegroundColor Green
    exit 0
}

Etape "Arrêt de Dépensio"
$arrete = $true
docker compose stop
Verifier "Arrêt impossible."

Etape "Sauvegarde"
$dossier = Join-Path $Sauvegardes (Get-Date -Format "yyyy-MM-dd_HHmmss")
try {
    New-Item -ItemType Directory -Path (Join-Path $dossier "application") -Force -ErrorAction Stop | Out-Null
} catch { Echec "Impossible de créer le dossier de sauvegarde." }
$donnees = Join-Path $dossier "donnees"
docker cp depensio:/app/data $donnees
Verifier "La copie des données a échoué."
$base = Join-Path $donnees "depensio.db"
if (-not (Test-Path $base) -or (Get-Item $base).Length -eq 0) { Echec "depensio.db absent ou vide dans la sauvegarde." }
try {
    Get-ChildItem -LiteralPath $racine -Force -ErrorAction Stop |
        Copy-Item -Destination (Join-Path $dossier "application") -Recurse -Force -ErrorAction Stop
} catch { Echec "La copie du dossier de l'application a échoué : $_" }
Write-Host "Sauvegarde : $dossier" -ForegroundColor Green

Etape "Téléchargement de la nouvelle version"
git pull --ff-only
Verifier "git pull a échoué."

Etape "Reconstruction et redémarrage"
docker compose up -d --build
Verifier "La reconstruction a échoué. Sauvegarde : $dossier"
$arrete = $false
Start-Sleep -Seconds 10
foreach ($nom in "depensio", "depensio-https") {
    $etat = docker inspect -f "{{.State.Status}} {{.RestartCount}}" $nom
    if ($LASTEXITCODE -ne 0 -or "$etat" -ne "running 0") {
        docker compose logs --tail 30
        Echec "Le conteneur $nom ne fonctionne pas correctement ($etat). Sauvegarde : $dossier"
    }
}

Write-Host "`nMise à jour terminée. Ouvrez Dépensio et faites Ctrl + F5." -ForegroundColor Green
