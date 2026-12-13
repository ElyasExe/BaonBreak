@echo off
rem Demo mode: sample data, no Firebase. Login: juan@school.ph / secret123
if "%PORT%"=="" set PORT=8091
cd /d "%~dp0"
call D:\flutter\bin\flutter.bat run -d web-server --web-port %PORT% --web-hostname localhost -t test/demo_main.dart
