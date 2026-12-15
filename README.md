# Bluetooth multipoint handoff on Omarchy

If your headphones play audio from Omarchy, switch to your phone, then stay silent when you pause the phone and resume the laptop, try enabling **PipeWire’s dummy AVRCP player**.

In our tests, the headphones stayed connected and Linux showed an active, unmuted stereo output. This workaround restored audio without disconnecting the phone or disabling Android’s **Media audio** or **Phone calls** options.

The setting applies to all Bluetooth devices in your user session. It needs no device address, per-app rule, or background script. We tested it with Soundcore Q11i headphones; other multipoint devices may handle switching differently.

## Set it up

Choose the installer or the manual steps below. Run as your desktop user on Omarchy with WirePlumber 0.5, **without `sudo`**. Both methods restart WirePlumber, briefly interrupting audio.

### Quick install

```bash
git clone https://github.com/ukercode/omarchy-bluetooth-multipoint.git
cd omarchy-bluetooth-multipoint
bash install.sh
```

The [installer](install.sh) writes the WirePlumber fragment, disables `mpris-proxy.service` if enabled or running, and restarts WirePlumber. Save the previous proxy state if printed for [rollback](#undo-the-workaround). The [mpv plugin](#optional-headset-playpause-controls-for-mpv) is optional and installed separately.

You can rerun the installer with an identical fragment. If the file differs, even by comments, the installer stops before changing services. Review the existing file rather than overwriting it.

Reconnect the headphones to the laptop, select them as the stereo output, and [test the handoff](#test-the-handoff).

## Manual installation

### 1. Check for an existing Bluetooth media proxy

```bash
systemctl --user is-enabled mpris-proxy.service
systemctl --user is-active mpris-proxy.service
```

Note both results for rollback. If the proxy is enabled or running, disable it to avoid registering competing Bluetooth players:

```bash
systemctl --user disable --now mpris-proxy.service
```

If the unit is missing or already disabled and inactive, skip that command.

### 2. Enable the dummy player

```bash
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/wireplumber/wireplumber.conf.d"
mkdir -p "$config_dir"
cat > "$config_dir/60-bluez-dummy-avrcp.conf" <<'EOF'
monitor.bluez.properties = {
  bluez5.dummy-avrcp-player = true
}
EOF

systemctl --user restart wireplumber.service
```

Restarting WirePlumber briefly interrupts audio. Reconnect the headphones to the laptop, leave the phone connected, and select the headphones as the stereo output.

## Test the handoff

1. Play audio on the laptop and confirm you hear it through the headphones.
2. Pause the laptop. Play something on the phone and confirm you hear it.
3. Pause the phone. Resume playback on the laptop.
4. Listen for at least 10 seconds. Audio should return without reconnecting either device.

To test without mpv’s media-control plugin, close other players and run this with a local audio file. Use the space bar to pause and resume:

```bash
mpv --no-config --load-scripts=no --no-video /path/to/song.mp3
```

If audio stays silent, run `wpctl status` and check which output the player is using. Confirm `systemctl --user is-active wireplumber.service` reports `active`, then try a fresh laptop Bluetooth connection.

## Optional: headset play/pause controls for mpv

Audio handoff and playback controls are separate. In our test, plain mpv regained audio, but the headset button didn’t pause it. Installing the MPRIS plugin let the Omarchy desktop control mpv:

```bash
omarchy pkg add mpv-mpris
```

Restart mpv normally, without the test flags above. Both Pause and Play worked with `mpris-proxy.service` still stopped.

## Why this can help

Bluetooth stereo audio (A2DP) and playback status (AVRCP) travel separately. Before the workaround, the headphones accepted stream suspend and start requests even when playback stayed silent.

`mpris-proxy` forwards information from desktop media players that support MPRIS. That worked for Chromium in our tests, but results depended on which players were registered. PipeWire’s dummy player instead reports `PLAYING` when PipeWire acquires the Bluetooth audio transport and `STOPPED` when it releases it.

During the successful phone-to-laptop handoff, we observed `STOPPED` → `PLAYING` over Bluetooth with **no MPRIS players registered** and the proxy stopped. This shows the workaround can work without app integration. It doesn’t establish why the headphones stayed silent before.

**Tradeoff:** The dummy player tracks the Bluetooth connection’s audio activity, not each app’s play/pause state. If another stream keeps the transport open, pausing one app may not produce a status change. Don’t rely on the dummy player for track metadata or per-app controls.

Tested on Omarchy with Intel AX201 Bluetooth, BlueZ 5.88, PipeWire 1.6.12, WirePlumber 0.5.19, Soundcore Q11i headphones, and an Android phone.

## Undo the workaround

Remove the configuration fragment and restart WirePlumber:

```bash
rm "${XDG_CONFIG_HOME:-$HOME/.config}/wireplumber/wireplumber.conf.d/60-bluez-dummy-avrcp.conf"
systemctl --user restart wireplumber.service
```

Restore the proxy according to the two results you noted earlier:

| Previous state | Command |
| --- | --- |
| Enabled and active | `systemctl --user enable --now mpris-proxy.service` |
| Enabled but inactive | `systemctl --user enable mpris-proxy.service` |
| Enabled-runtime and active | `systemctl --user enable --runtime --now mpris-proxy.service` |
| Enabled-runtime but inactive | `systemctl --user enable --runtime mpris-proxy.service` |
| Disabled but active | `systemctl --user start mpris-proxy.service` |
| Disabled and inactive, or missing | None |

Reconnect the headphones to the laptop. The optional mpv plugin works independently of the WirePlumber setting.

## References

- [WirePlumber Bluetooth configuration](https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/bluetooth.html)
- [PipeWire 1.6.12 Bluetooth implementation](https://github.com/PipeWire/pipewire/blob/1.6.12/spa/plugins/bluez5/bluez5-dbus.c) — search for `spa_bt_player_set_state` and `bluez5.dummy-avrcp-player`
- [mpv-mpris](https://github.com/hoyon/mpv-mpris)
