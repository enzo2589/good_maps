@echo off
echo ========================================================
echo          Good Maps - Lancement de l'application
echo ========================================================
echo Verification du build web...
if not exist "build\web\index.html" (
    echo Compilation de l'application Web...
    call flutter build web --release
)

echo.
echo Lancement du serveur Web local sur le port 8080...
start "" http://localhost:8080
python -m http.server 8080 --directory build/web
pause
