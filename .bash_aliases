# eza aliases

alias ls='eza --icons=auto'
alias ll='eza -l --icons=auto --git'
alias la='eza -la --icons=auto --git'
alias llt='eza --tree --level=2 --icons=auto'   # long lit tree
alias l='eza -l --icons=auto'
alias lg='eza -l --git --icons=auto'
alias ldot='eza -ld .* --icons=auto'
alias bat='batcat'
alias fd='fdfind'

# terminal and env
if [ -n "$ZSH_VERSION" ]; then
  alias envpull='source ~/.zshrc'
elif [ -n "$BASH_VERSION" ]; then
  alias envpull='source ~/.bashrc'
fi


# git
alias gco='git checkout'
alias gs='git status'
alias glo='git log --oneline'

alias py3=python3
alias tdev=~/Documents/scripts/tmux-dev.sh
alias uup='sudo apt-fast update && sudo apt-fast upgrade'
alias af='sudo apt-fast'
alias arem='sudo apt-fast autoremove'

# Custom func

genpass() {
    local len="${1:-16}"
    openssl rand -base64 "$((len * 2))" | tr -dc '[:alnum:]' | head -c "$len"; echo
}

lcnew() {
    aced lc problem -u "$1" -c | tee /dev/tty | awk '/Created template file at/ {print $NF}' | xargs -r zed
}

## === adb auto connect via QR code ===
## sudo apt install -y qrencode avahi-utils

adb-qr() {
  local name="studio-$(date +%s)"
  local pass=$(tr -dc '0-9' </dev/urandom | head -c 12)
  local qr_img="/tmp/adb-qr-$$.png"
  local viewer_pid=""
  local pair_addr=""
  local connect_addr=""
  local ip=""

  qrencode -s 12 -m 4 -l H -o "$qr_img" "WIFI:T:ADB;S:${name};P:${pass};;"

  # Launch a viewer directly so we have its exact PID to close it later
  for v in loupe eog feh gwenview xviewer display; do
    if command -v "$v" >/dev/null 2>&1; then
      "$v" "$qr_img" >/dev/null 2>&1 &
      viewer_pid=$!
      break
    fi
  done

  # Fallback if none of the viewers above are installed
  if [[ -z "$viewer_pid" ]]; then
    xdg-open "$qr_img" >/dev/null 2>&1 &
    viewer_pid=$!
  fi

  echo "Scan the opened QR image on your phone..."

  # 1. Wait for pairing broadcast
  for i in {1..60}; do
    pair_addr=$(adb mdns services 2>/dev/null | awk -v n="$name" '$1==n && $2=="_adb-tls-pairing._tcp" {print $3; exit}')
    if [[ -z "$pair_addr" ]]; then
      pair_addr=$(avahi-browse -rpt _adb-tls-pairing._tcp 2>/dev/null | awk -F';' -v n="$name" '$1=="=" && $3=="IPv4" && $4==n {print $8":"$9; exit}')
    fi
    [[ -n "$pair_addr" ]] && break
    sleep 1
  done

  # Close the image window and delete the temp file
  [[ -n "$viewer_pid" ]] && kill "$viewer_pid" 2>/dev/null
  rm -f "$qr_img"

  if [[ -z "$pair_addr" ]]; then
    echo "Timed out waiting for QR scan."
    return 1
  fi

  echo "Pairing with $pair_addr..."
  adb pair "$pair_addr" "$pass" || return 1

  # 2. Auto-discover the connect port and connect
  ip="${pair_addr%%:*}"
  echo "Connecting to $ip..."
  for i in {1..10}; do
    connect_addr=$(adb mdns services 2>/dev/null | awk -v ip="$ip" '$2=="_adb-tls-connect._tcp" && index($3, ip":")==1 {print $3; exit}')
    if [[ -z "$connect_addr" ]]; then
      connect_addr=$(avahi-browse -rpt _adb-tls-connect._tcp 2>/dev/null | awk -F';' -v ip="$ip" '$1=="=" && $3=="IPv4" && $8==ip {print $8":"$9; exit}')
    fi
    [[ -n "$connect_addr" ]] && break
    sleep 1
  done

  if [[ -n "$connect_addr" ]]; then
    adb connect "$connect_addr" && adb devices -l
  else
    echo "Paired! Connect manually with: adb connect ${ip}:<CONNECT_PORT>"
  fi
}
