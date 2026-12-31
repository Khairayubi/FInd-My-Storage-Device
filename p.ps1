# ===== CONFIG =====
$SUPABASE_URL  = "https://ilqlrlrvfbaicoaafnvl.supabase.co"   # your project URL
$SUPABASE_KEY  = "sb_publishable_WobTDJaEXvcRrsOrCVhzIQ_odMzA4Bg"     # from Settings > API
$NTFY_TOPIC    = "Lost_usb_windows"

# ===== COLLECT INFO =====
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

# ===== SEND TO NTFY =====
try {
    Invoke-RestMethod "https://ntfy.sh/$NTFY_TOPIC" `
        -Method Post -ContentType "text/plain" `
        -Headers @{ Title = "Lost device found (Windows)" } `
        -Body $msg
    Write-Host "[OK] Sent to ntfy"
} catch {
    Write-Host "[WARN] ntfy failed: $_"
}

# ===== SEND TO SUPABASE =====
$payload = @{
    hostname  = $env:COMPUTERNAME
    username  = "$env:USERDOMAIN\$env:USERNAME"
    model     = "$($cs.Manufacturer) $($cs.Model)"
    ip        = $geo.ip
    location  = "$($geo.city), $($geo.region), $($geo.country)"
    geo_loc   = $geo.loc
    org       = $geo.org
    networks  = $wifi
    profiles  = $prof
} | ConvertTo-Json -Depth 3

try {
    Invoke-RestMethod "$SUPABASE_URL/rest/v1/lost_device_reports" `
        -Method Post `
        -ContentType "application/json" `
        -Headers @{
            apikey = $SUPABASE_KEY
            Authorization = "Bearer $SUPABASE_KEY"
            Prefer = "return=minimal"
        } `
        -Body $payload
    Write-Host "[OK] Saved to Supabase"
} catch {
    Write-Host "[WARN] Supabase failed: $($_.Exception.Message)"
    if ($_.ErrorDetails.Message) { Write-Host $_.ErrorDetails.Message }
}