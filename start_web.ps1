# Script de déploiement et lancement local de Good Maps
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "         Good Maps - Déploiement & Lancement            " -ForegroundColor Green
Write-Host "========================================================" -ForegroundColor Cyan

if (-not (Test-Path "build\web\index.html")) {
    Write-Host "Compilation de l'application Web..." -ForegroundColor Yellow
    flutter build web --release
}

Write-Host "Application prête sur http://localhost:8080" -ForegroundColor Green
Start-Process "http://localhost:8080"

Write-Host "Démarrage du serveur local..." -ForegroundColor Gray
python -m http.server 8080 --directory build/web
