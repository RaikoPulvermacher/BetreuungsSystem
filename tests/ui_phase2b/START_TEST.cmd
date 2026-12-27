@echo off
cd /d "%~dp0"
echo Testdatenbank mit ausschliesslich fiktiven Daten. Docker Desktop muss laufen.
docker compose -f compose.yaml up --build
echo.
echo Bei Erfolg im Browser http://127.0.0.1:8765/signature.html oeffnen.
pause
