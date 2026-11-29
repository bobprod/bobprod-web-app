# Installe et lance bobprod en local (Windows / PowerShell).
# Usage : depuis le dossier webapp, lancer  .\scripts\setup-local.ps1

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

$nodeVersion = (node -v) -replace '^v', ''
$major = [int]($nodeVersion.Split('.')[0])
if ($major -lt 22) {
    Write-Error "Node 22 ou plus recent requis (version actuelle : $nodeVersion)."
    exit 1
}

if (-not (Test-Path "server\.env")) {
    $jwt = node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
    $llm = node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
    $adminPass = node -e "console.log(require('crypto').randomBytes(12).toString('base64url'))"
    @"
PORT=3001
NODE_ENV=development
JWT_SECRET=$jwt
LLM_ENCRYPTION_KEY=$llm
ADMIN_USERNAME=admin
ADMIN_PASSWORD=$adminPass
"@ | Set-Content -Encoding UTF8 "server\.env"
    Write-Host ""
    Write-Host "Fichier server\.env cree. Mot de passe admin : $adminPass" -ForegroundColor Yellow
    Write-Host "Note-le : il est stocke uniquement dans server\.env (non versionne)."
    Write-Host ""
} else {
    Write-Host "server\.env existe deja, on le conserve."
}

npm install

Write-Host ""
Write-Host "Lancement : site http://localhost:5173  |  admin http://localhost:5173/admin" -ForegroundColor Green
npm run dev:all
