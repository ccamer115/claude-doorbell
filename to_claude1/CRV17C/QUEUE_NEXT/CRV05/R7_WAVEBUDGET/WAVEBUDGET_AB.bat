@echo off
rem PC row C21 Tue 15 Dec 2026: wavebudget_v70 PC heavy budget on the survival host (Claude2). Run from the game tree root on a quiet PC.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0WAVEBUDGET_AB.ps1" %*
exit /b %ERRORLEVEL%
