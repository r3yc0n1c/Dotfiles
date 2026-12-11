#!/data/data/com.termux/files/usr/bin/bash

CONFIG="$HOME/garage/garage.toml"
PID_FILE="$HOME/garage/garage.pid"

if [ -f "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    sleep 1
    kill -9 "$PID" 2>/dev/null
    echo "Stopped Garage (PID: $PID)."
  fi
  rm -f "$PID_FILE"
else
  pkill -f "garage -c $CONFIG server" && echo "Stopped Garage." || echo "Garage was not running."
fi
