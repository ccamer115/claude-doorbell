@echo off
rem PC row C22 Tue 15 Dec 2026: flyinfog_v70 frame/memory cost on the real fly-in (Claude2). Run from the game tree root on a quiet PC.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0FLYINFOG_AB.ps1" %*
exit /b %ERRORLEVEL%
