@echo off
rem N1 x-netquit with its red in one command (Claude2, 15 Dec). Run from the game tree root.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0NETQUIT_AB.ps1" %*
exit /b %ERRORLEVEL%
