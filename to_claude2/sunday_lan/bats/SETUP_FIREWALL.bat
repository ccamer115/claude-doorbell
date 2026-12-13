@echo off
rem Run ONCE per PC, right-click > Run as administrator. Opens the two LAN ports Project Reach uses (24567 game, 24568 host finder) on PRIVATE networks only.
net session >nul 2>&1 || (echo Please right-click SETUP_FIREWALL.bat and choose "Run as administrator". & pause & exit /b 1)
netsh advfirewall firewall delete rule name="Project Reach LAN" >nul 2>&1
netsh advfirewall firewall add rule name="Project Reach LAN" dir=in action=allow protocol=UDP localport=24567-24568 profile=private
netsh advfirewall firewall add rule name="Project Reach LAN" dir=in action=allow program="%~dp0ProjectReach.exe" profile=private
echo.
echo Done. Also check: Settings ^> Network ^& internet ^> your Wi-Fi or Ethernet ^> Network profile = Private.
pause
