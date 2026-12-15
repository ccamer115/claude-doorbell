# CC5 FRIEND_NETCHECK: READ-ONLY look at what can stop a friend's PC from joining a Project Reach LAN game. Changes nothing. Fiction: a video game.
# Use: powershell -NoProfile -ExecutionPolicy Bypass -File FRIEND_NETCHECK.ps1 -Exe "C:\ReachFriend\ProjectReach.exe" [-HostAddr 192.168.1.20]
# Prints one line per check (OK / WARN / FAIL) and a last line "NETCHECK <worst>". Exit 0 OK, 1 WARN, 2 FAIL.
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [string]$HostAddr = "",
    [int]$Port = 24567
)
$ErrorActionPreference = "Continue"
$worst = 0
function Say([int]$lvl, [string]$what) {
    $tag = @("OK  ", "WARN", "FAIL")[$lvl]
    Write-Output ("{0} {1}" -f $tag, $what)
    if ($lvl -gt $script:worst) { $script:worst = $lvl }
}

# 1. the game files
if (Test-Path -LiteralPath $Exe) { Say 0 ("game found: " + $Exe) } else { Say 2 ("no game at " + $Exe + " (unzip the build first)") }
$pck = [System.IO.Path]::ChangeExtension($Exe, ".pck")
if (Test-Path -LiteralPath $pck) { Say 0 ("pck found: " + (Split-Path -Leaf $pck)) } else { Say 1 "no .pck next to the exe (fine only if the pck is embedded)" }

# 2. network profile of every connected adapter (Public blocks the game unless its rule covers Public)
$profiles = @(Get-NetConnectionProfile -ErrorAction SilentlyContinue)
if ($profiles.Count -eq 0) { Say 2 "no connected network" }
foreach ($p in $profiles) {
    $line = "network '{0}' on {1}: {2}" -f $p.Name, $p.InterfaceAlias, $p.NetworkCategory
    if ("$($p.NetworkCategory)" -eq "Public") { Say 1 ($line + " (set it to Private: Settings > Network > Wi-Fi > this network > Private)") } else { Say 0 $line }
}
if ($profiles.Count -gt 1) { Say 1 ("{0} networks connected at once (VPN, Ethernet + Wi-Fi): the game picks one card; if no host is found, type the host's code" -f $profiles.Count) }

# 3. firewall on/off per profile
foreach ($fp in @(Get-NetFirewallProfile -ErrorAction SilentlyContinue)) {
    Say 0 ("firewall {0}: {1}, inbound default {2}" -f $fp.Name, $(if ($fp.Enabled) { "on" } else { "off" }), $fp.DefaultInboundAction)
}

# 4. firewall rules for THIS exe (rules are per exe path: a new folder = no rule = Windows asks on first start)
$rules = @()
try {
    $full = (Resolve-Path -LiteralPath $Exe -ErrorAction Stop).Path
    $rules = @(Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue | Where-Object { $_.Program -ieq $full } | Get-NetFirewallRule -ErrorAction SilentlyContinue)
} catch { $full = $Exe }
if ($rules.Count -eq 0) {
    Say 0 "no firewall rule for this exe yet: Windows will ask on the first start; tick Private (and Public only if the Wi-Fi is Public) and press Allow"
}
foreach ($r in $rules) {
    $line = "rule '{0}': {1} {2}, profiles {3}, enabled {4}" -f $r.DisplayName, $r.Direction, $r.Action, $r.Profile, $r.Enabled
    if ("$($r.Action)" -eq "Block" -and "$($r.Direction)" -eq "Inbound" -and "$($r.Enabled)" -eq "True") {
        Say 2 ($line + " -> the LAN finder cannot hear the host. Fix: Windows Security > Firewall > Allow an app > ProjectReach > tick Private (or remove this block rule)")
    } else { Say 0 $line }
}

# 5. the game's ports already taken (another copy still running?)
foreach ($pp in @($Port, ($Port + 1))) {
    $busy = @(Get-NetUDPEndpoint -LocalPort $pp -ErrorAction SilentlyContinue)
    if ($busy.Count -gt 0) {
        $owner = (Get-Process -Id $busy[0].OwningProcess -ErrorAction SilentlyContinue).ProcessName
        Say 1 ("UDP {0} already in use by {1}: close other copies of the game first" -f $pp, $owner)
    } else { Say 0 ("UDP {0} free" -f $pp) }
}

# 6. this PC's addresses (the host's code carries the host's address; a friend on another subnet needs the long code)
$ips = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" })
foreach ($ip in $ips) { Say 0 ("address {0}/{1} on {2}" -f $ip.IPAddress, $ip.PrefixLength, $ip.InterfaceAlias) }
if ($ips.Count -eq 0) { Say 2 "no usable IPv4 address" }

# 7. optional: can this PC reach the host at all (ICMP may be blocked by the host: WARN, not FAIL)
if ($HostAddr -ne "") {
    $h = ($HostAddr -split ":")[0]
    if (Test-Connection -ComputerName $h -Count 2 -Quiet -ErrorAction SilentlyContinue) { Say 0 ("host {0} answers ping" -f $h) }
    else { Say 1 ("host {0} does not answer ping (guest Wi-Fi / client isolation, or the host blocks ping)" -f $h) }
}

Write-Output ("NETCHECK " + @("OK", "WARN", "FAIL")[$worst])
exit $worst
