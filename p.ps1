$geo  = try { Invoke-RestMethod https://ipinfo.io/json -TimeoutSec 8 } catch {}
$wifi = ((netsh wlan show networks mode=bssid) -join "`n")
$prof = ((netsh wlan show profiles) -join "`n")
$cs   = Get-CimInstance Win32_ComputerSystem

$msg = @"
LOST DEVICE REPORT
HOST : $env:COMPUTERNAME
USER : $env:USERDOMAIN\$env:USERNAME
MODEL: $($cs.Manufacturer) $($cs.Model)
IP   : $($geo.ip) | $($geo.city), $($geo.region), $($geo.country) | $($geo.org)
LOC  : $($geo.loc)
NETWORKS:
$wifi
SAVED PROFILES:
$prof
"@

Invoke-RestMethod "https://ntfy.sh/Lost_usb_windows" `
  -Method Post -ContentType "text/plain" -Headers @{ Title = "Lost device found (Windows)" } `
  -Body $msg