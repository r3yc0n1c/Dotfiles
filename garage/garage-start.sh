#!/data/data/com.termux/files/usr/bin/bash

CONFIG="$HOME/garage/garage.toml"
LOG="$HOME/garage/garage.log"
PID_FILE="$HOME/garage/garage.pid"

if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "Garage is already running (PID: $(cat "$PID_FILE"))."
  exit 0
fi

if pgrep -f "garage -c $CONFIG server" >/dev/null; then
  echo "Garage is already running."
  exit 0
fi

termux-wake-lock
nohup garage -c "$CONFIG" server > "$LOG" 2>&1 &
echo $! > "$PID_FILE"

sleep 1
if kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "Garage started successfully (PID: $(cat "$PID_FILE"))."
else
  echo "Failed to start Garage. Check logs: $LOG"
  rm -f "$PID_FILE"
  exit 1
fi
