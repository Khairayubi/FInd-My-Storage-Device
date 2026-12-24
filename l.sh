#!/bin/bash
(
geo=$(curl -s --max-time 8 https://ipinfo.io/json)
wifi=$(nmcli -f SSID,BSSID,SIGNAL,CHAN dev wifi list 2>/dev/null)
msg="LOST DEVICE REPORT (Linux)
HOST : $(hostname)
USER : $(whoami)
OS   : $(uname -a)
IP/LOC: $(echo "$geo" | grep -E '"ip"|"city"|"region"|"country"|"loc"|"org"' | tr -d ' \",')
NETWORKS:
$wifi"

curl -s -H "Title: Lost device found (Linux)" -d "$msg" https://ntfy.sh/Lost_usb_alerts) >/dev/null 2>&1 &