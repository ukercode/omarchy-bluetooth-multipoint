#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/wireplumber/wireplumber.conf.d"
config_file="$config_dir/60-bluez-dummy-avrcp.conf"
config='monitor.bluez.properties = {
  bluez5.dummy-avrcp-player = true
}'

mkdir -p "$config_dir"

if [[ -e "$config_file" || -L "$config_file" ]]; then
  if [[ ! -f "$config_file" ]] || ! cmp -s "$config_file" <(printf '%s\n' "$config"); then
    printf 'Existing configuration differs; review %s before continuing.\n' \
      "$config_file" >&2
    exit 1
  fi
else
  (set -o noclobber; printf '%s\n' "$config" > "$config_file")
fi

proxy=mpris-proxy.service
enabled=$(systemctl --user is-enabled "$proxy" 2>/dev/null || true)
active=$(systemctl --user is-active "$proxy" 2>/dev/null || true)

if [[ "$enabled" == enabled || "$enabled" == enabled-runtime || "$active" == active ]]; then
  printf 'Previous proxy state (save for rollback): %s, %s\n' "$enabled" "$active"
  if [[ "$enabled" == enabled-runtime ]]; then
    systemctl --user disable --runtime --now "$proxy"
  else
    systemctl --user disable --now "$proxy"
  fi
fi

systemctl --user restart wireplumber.service
printf 'Installed %s\nReconnect your headphones and test phone-to-laptop handoff.\n' \
  "$config_file"
