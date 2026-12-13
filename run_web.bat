@echo off
rem Serves BaonBreak at http://localhost:%PORT% (default 8090).
if "%PORT%"=="" set PORT=8090
cd /d "%~dp0"
call D:\flutter\bin\flutter.bat run -d web-server --web-port %PORT% --web-hostname localhost
