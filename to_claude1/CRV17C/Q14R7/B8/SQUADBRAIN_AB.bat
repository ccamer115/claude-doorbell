@echo off
rem B8 one-command PC row: squadbrain/squaddecide ON vs OFF vs DECOFF on AIBUDGET (quiet PC). Run from the game tree root. Args pass through, e.g. -Ns "100" -Rounds 3
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0SQUADBRAIN_AB.ps1" %*
exit /b %ERRORLEVEL%
