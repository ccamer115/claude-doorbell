# CC5 fixture (cloud, pwsh on Linux): stub the Windows network cmdlets, run FRIEND_NETCHECK.ps1 in two states. Functions beat cmdlets in lookup.
param([string]$Case = "clean")
$exe = Join-Path ([System.IO.Path]::GetTempPath()) "cc5fx/ProjectReach.exe"
New-Item -ItemType Directory -Force -Path (Split-Path $exe) | Out-Null
Set-Content -Path $exe -Value "stub"; Set-Content -Path ([System.IO.Path]::ChangeExtension($exe, ".pck")) -Value "stub"
$global:CC5Case = $Case
function global:Get-NetConnectionProfile { param($ErrorAction) [pscustomobject]@{ Name = "HomeWiFi"; InterfaceAlias = "Wi-Fi"; NetworkCategory = $(if ($global:CC5Case -eq "red") { "Public" } else { "Private" }) } }
function global:Get-NetFirewallProfile { param($ErrorAction) [pscustomobject]@{ Name = "Private"; Enabled = $true; DefaultInboundAction = "NotConfigured" } }
function global:Get-NetFirewallApplicationFilter { param($ErrorAction) if ($global:CC5Case -eq "red") { [pscustomobject]@{ Program = (Resolve-Path $exe).Path } } }
function global:Get-NetFirewallRule { param($ErrorAction) process { [pscustomobject]@{ DisplayName = "projectreach.exe"; Direction = "Inbound"; Action = "Block"; Profile = "Private, Public"; Enabled = "True" } } }
function global:Get-NetUDPEndpoint { param($LocalPort, $ErrorAction) }
function global:Get-NetIPAddress { param($AddressFamily, $ErrorAction) [pscustomobject]@{ IPAddress = "192.168.1.31"; PrefixLength = 24; InterfaceAlias = "Wi-Fi" } }
& (Join-Path $PSScriptRoot "../FRIEND_NETCHECK.ps1") -Exe $exe
Write-Output ("FIXTURE {0} exit {1}" -f $Case, $LASTEXITCODE)
