@echo off
chcp 65001 >nul
rem Clean restart of CodeBuddy CN with the CDP debug port.
rem Why not restart_debug.cmd: it kills and starts with almost no gap, so the old
rem instance's 9333 socket can still be around and Chromium silently fails to bind
rem the devtools port. This waits, kills both gracefully and forcefully, pauses long
rem enough for the socket to be released, then starts and verifies.
setlocal
set "EXE=%LOCALAPPDATA%\Programs\CodeBuddy CN\CodeBuddy CN.exe"
set "LOG=%~dp0restart_result.log"

timeout /t 15 /nobreak >nul

echo [%DATE% %TIME%] closing all CodeBuddy processes >> "%LOG%"
taskkill /im "CodeBuddy CN.exe" >nul 2>&1
timeout /t 8 /nobreak >nul
taskkill /f /im "CodeBuddy CN.exe" >nul 2>&1
timeout /t 8 /nobreak >nul

echo [%DATE% %TIME%] starting with --remote-debugging-port=9333 >> "%LOG%"
start "" "%EXE%" --remote-debugging-port=9333
timeout /t 20 /nobreak >nul

netstat -ano | findstr /c:":9333" | findstr /c:"LISTENING" >nul
if errorlevel 1 (
  echo [%DATE% %TIME%] FAIL port 9333 not listening >> "%LOG%"
) else (
  echo [%DATE% %TIME%] OK port 9333 listening >> "%LOG%"
)
exit /b 0
