#!/data/data/com.termux/files/usr/bin/bash

# Colors
C1='\033[1;36m' # Cyan bold
C2='\033[1;32m' # Green bold
C3='\033[1;33m' # Yellow bold
C4='\033[1;35m' # Magenta bold
RST='\033[0m'   # Reset

# System Info
MODEL="$(getprop ro.product.marketname) ($(getprop ro.product.model))"
OS="Android $(getprop ro.build.version.release) (SDK $(getprop ro.build.version.sdk))"
KERNEL="$(uname -r | cut -d'-' -f1) ($(uname -m))"
UPTIME="$(uptime -p | sed 's/up //')"
CPU="$(nproc) Cores @ $(awk '{printf "%.2f GHz", $1/1000000}' /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq 2>/dev/null || echo '2.20 GHz')"

# Memory & Storage
RAM=$(free -h | awk '/^Mem:/ {print $3 " / " $2 " (" $7 " avail)"}')
DISK=$(df -h /data | awk 'NR==2 {print $3 " / " $2 " (" $5 " used)"}')

# Battery & Temp (via dumpsys if ADB connected, else sysfs fallback)
BAT_INFO=$(adb shell dumpsys battery 2>/dev/null)
if [ -n "$BAT_INFO" ]; then
    BAT_LVL=$(echo "$BAT_INFO" | awk '/level:/ {print $2}')%
    BAT_TEMP=$(echo "$BAT_INFO" | awk '/temperature:/ {printf "%.1f°C", $2/10}')
    BAT_STAT=$(echo "$BAT_INFO" | awk '/status:/ {print $2}')
    [ "$BAT_STAT" = "2" ] && BAT_STATE="Charging" || BAT_STATE="Discharging"
    BATTERY="$BAT_LVL ($BAT_STATE) | Temp: $BAT_TEMP"
else
    BATTERY="Run 'adb connect' for live battery/temp"
fi

# Network & Services
LAN_IP=$(ip -4 addr show wlan0 2>/dev/null | awk '/inet / {print $2}' | cut -d/ -f1)
TS_IP=$(ip -4 addr show tun0 2>/dev/null | awk '/inet / {print $2}' | cut -d/ -f1)
[ -z "$LAN_IP" ] && LAN_IP="Disconnected"
[ -z "$TS_IP" ] && TS_IP="Offline"

SSHD_STAT=$(pgrep -x sshd >/dev/null && echo -e "${C2}Running (8022)${RST}" || echo -e "${C3}Stopped${RST}")
PM2_COUNT=$(command -v pm2 >/dev/null && pm2 jlist 2>/dev/null | grep -o '"status":"online"' | wc -l || echo "N/A")

# Output
echo -e ""
echo -e "${C1}       .---.        ${C4}$(whoami)@poco-c61${RST}"
echo -e "${C1}      /     \\       ${RST}------------------------"
echo -e "${C1}     |  (o)  |      ${C1}Device:${RST}    $MODEL"
echo -e "${C1}     |   _   |      ${C1}OS:${RST}        $OS"
echo -e "${C1}     |  |_|  |      ${C1}Kernel:${RST}    $KERNEL"
echo -e "${C1}     |       |      ${C1}Uptime:${RST}    $UPTIME"
echo -e "${C1}     |  [=]  |      ${C1}CPU:${RST}       $CPU"
echo -e "${C1}      \\_____/       ${C1}RAM:${RST}       $RAM"
echo -e "${C1}                    ${C1}Storage:${RST}   $DISK"
echo -e "${C1}   POCO C61 NODE    ${C1}Battery:${RST}   $BATTERY"
echo -e "${C1}                    ${C1}Wi-Fi IP:${RST}  $LAN_IP"
echo -e "${C1}                    ${C1}Tailscale:${RST} $TS_IP"
echo -e "${C1}                    ${C1}SSH:${RST}       $SSHD_STAT"
echo -e "${C1}                    ${C1}PM2 Apps:${RST}  $PM2_COUNT online"
echo -e ""
