@echo off
rem PC timing row SEATCAP_AB (Claude2, 14 Dec). Run from the game tree root on a quiet PC. Args pass through.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SEATCAP_AB.ps1" %*
exit /b %ERRORLEVEL%
