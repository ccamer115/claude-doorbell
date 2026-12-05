# quiet.ps1: is the PC quiet enough for a timing run? Prints "QUIET ..." or "BUSY <why>". Same rule as the PC queue's gate.
param([int]$Cpu = 12, [int]$Gpu = 10, [int]$Idle = 600, [string]$Procs = 'blender|ffmpeg|ProjectReach|godot')
Add-Type @'
using System; using System.Runtime.InteropServices;
public class ReachIdle { [StructLayout(LayoutKind.Sequential)] public struct LII { public uint cbSize; public uint dwTime; }
  [DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LII l);
  public static uint Seconds() { LII l = new LII(); l.cbSize = 8; GetLastInputInfo(ref l); return ((uint)Environment.TickCount - l.dwTime) / 1000; } }
'@
$why = @()
$p = Get-Process | Where-Object { $_.ProcessName -match $Procs } | Select-Object -ExpandProperty ProcessName -Unique
if ($p) { $why += "running: " + ($p -join ',') }
$idleS = [ReachIdle]::Seconds()
if ($idleS -lt $Idle) { $why += "someone used the PC $idleS s ago" }
$c = ((Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 2 -MaxSamples 4).CounterSamples | Measure-Object CookedValue -Average).Average
if ($c -gt $Cpu) { $why += ("cpu {0:N0} %" -f $c) }
try { $g = ((Get-Counter '\GPU Engine(*engtype_3D)\Utilization Percentage' -ErrorAction Stop).CounterSamples | Measure-Object CookedValue -Sum).Sum } catch { $g = 0 }
if ($g -gt $Gpu) { $why += ("gpu {0:N0} %" -f $g) }
if ($why) { "BUSY " + ($why -join '; ') } else { "QUIET cpu {0:N0} % gpu {1:N0} % idle {2} s" -f $c, $g, $idleS }
