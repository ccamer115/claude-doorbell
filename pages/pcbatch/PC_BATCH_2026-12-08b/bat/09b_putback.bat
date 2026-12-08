@echo off
rem PC_BATCH 2026-12-08b (Claude2 L0). Edit the path below (or set TREE before calling).
if not defined TREE set "TREE=C:\EDIT\ME\V68 fold tree"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0putback_b.ps1" -Tree "%TREE%" -Stamp %1
