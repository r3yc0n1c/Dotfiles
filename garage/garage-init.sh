#!/data/data/com.termux/files/usr/bin/bash

CONFIG="$HOME/garage/garage.toml"
ZONE="${1:-dc1}"
CAPACITY="${2:-10G}"

# 1. Ensure Garage is running
if ! pgrep -f "garage -c $CONFIG server" >/dev/null; then
  echo "Garage is not running. Starting it first..."
  "$HOME/tools/garage-start.sh"
  sleep 2
fi

# 2. Fetch status output
STATUS_OUT=$(garage -c "$CONFIG" status 2>&1)
if [ $? -ne 0 ]; then
  echo "Error querying Garage status:"
  echo "$STATUS_OUT"
  exit 1
fi

# 3. Extract the first healthy node ID (16-char hex string)
NODE_ID=$(echo "$STATUS_OUT" | awk '/^[0-9a-f]{16}/ {print $1; exit}')

if [ -z "$NODE_ID" ]; then
  echo "Could not find a healthy Node ID. Status output:"
  echo "$STATUS_OUT"
  exit 1
fi

# 4. Check if layout is already configured
LAYOUT_OUT=$(garage -c "$CONFIG" layout show 2>&1)
if ! echo "$LAYOUT_OUT" | grep -q "No nodes currently have a role"; then
  echo "Layout is already initialized for node $NODE_ID:"
  echo "$LAYOUT_OUT"
  exit 0
fi

# 5. Assign zone & capacity and apply version 1
echo "Initializing Node ID: $NODE_ID (Zone: $ZONE, Capacity: $CAPACITY)..."
garage -c "$CONFIG" layout assign -z "$ZONE" -c "$CAPACITY" "$NODE_ID"
garage -c "$CONFIG" layout apply --version 1

echo "Garage layout initialized successfully!"
