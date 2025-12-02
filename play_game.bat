@echo off
echo ===================================================
echo STARTING NINJA FIGHT LOCAL SERVER
echo ===================================================
echo.
echo DO NOT CLOSE THIS WINDOW while playing.
echo.
echo Opening game in your browser...
start "" "http://localhost:8081"
echo.
echo If the browser does not open, go to: http://localhost:8081
echo.
call npm run serve-ubload
pause
