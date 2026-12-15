@echo off
chcp 65001 >nul
cd /d "%~dp0"
set PORT=8765
where py >nul 2>nul
if %errorlevel%==0 (
  start "EnglishAI Local Server" cmd /k "cd /d "%~dp0" && py -m http.server %PORT% --bind 127.0.0.1"
) else (
  where python >nul 2>nul
  if %errorlevel%==0 (
    start "EnglishAI Local Server" cmd /k "cd /d "%~dp0" && python -m http.server %PORT% --bind 127.0.0.1"
  ) else (
    echo Python was not found. Install Python or run: npx http-server
    pause
    exit /b 1
  )
)
timeout /t 2 /nobreak >nul
start "" "http://127.0.0.1:%PORT%/EnglishAI_v54_Video_Stories_Subtitles.html"
echo.
echo EnglishAI is running at http://127.0.0.1:%PORT%/
echo Keep the server window open while using EnglishAI.
echo Close that server window to stop it.
