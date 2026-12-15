@echo off
rem G22_RUN.bat (AA8): runs G22_RUN.ps1 from the game tree root. Fiction: a video game.
rem   G22_RUN.bat <Godot console exe> <QUEUE_NEXT kit folder> [extra args: -From A05 / -Only A12 / -NoStop]
if "%~2"=="" (echo usage: G22_RUN.bat ^<godot console exe^> ^<kit folder^> [-From Axx] [-Only Axx] [-NoStop] & exit /b 2)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0G22_RUN.ps1" -Godot "%~1" -Kit "%~2" %3 %4 %5
exit /b %errorlevel%
