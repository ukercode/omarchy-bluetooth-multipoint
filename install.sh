#!/usr/bin/env bash
set -euo pipefail

# Omarchy Bluetooth Multipoint
# Enable PipeWire's built-in dummy AVRCP player.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/wireplumber/wireplumber.conf.d"
CONFIG_FILE="$CONFIG_DIR/60-bluez-dummy-avrcp.conf"

CONFIG='monitor.bluez.properties = {
  bluez5.dummy-avrcp-player = true
}'

echo "Omarchy Bluetooth Multipoint"
echo "----------------------------"

if [[ $EUID -eq 0 ]]; then
  echo "Please run this script as your normal user, without sudo."
  exit 1
fi

mkdir -p "$CONFIG_DIR"

if [[ -e "$CONFIG_FILE" || -L "$CONFIG_FILE" ]]; then
  if [[ -f "$CONFIG_FILE" ]] &&
     cmp -s "$CONFIG_FILE" <(printf '%s\n' "$CONFIG"); then
    echo "Configuration already installed."
  else
    echo "An existing configuration was found:"
    echo "$CONFIG_FILE"
    echo "Please review it before continuing."
    exit 1
  fi
else
  echo "Installing WirePlumber configuration..."
  (set -o noclobber; printf '%s\n' "$CONFIG" > "$CONFIG_FILE")
fi

echo "Restarting WirePlumber..."
systemctl --user restart wireplumber.service

echo
echo "Installation complete!"
echo "Reconnect your Bluetooth headphones to apply the changes."
