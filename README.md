# Omarchy Bluetooth Multipoint

A simple workaround for Bluetooth multipoint audio handoff on Omarchy Linux using PipeWire's built-in dummy AVRCP player.

## The problem

Bluetooth audio not playing after mobile device handoff

## The solution

Enable PipeWire's built-in dummy AVRCP player through a simple WirePlumber configuration.

This allows PipeWire to report Bluetooth playback activity to your headphones, helping them determine when to switch audio sources.

- No additional packages.
- No background scripts.
- No device-specific configuration.
- No root privileges required.
- Easily reversible.

## Quick installation

```bash
git clone https://github.com/ukercode/omarchy-bluetooth-multipoint.git
cd omarchy-bluetooth-multipoint
./install.sh
```

Reconnect your Bluetooth headphones after installation.

## Manual installation

Create the WirePlumber configuration directory:

```bash
mkdir -p ~/.config/wireplumber/wireplumber.conf.d
```

Create the following file:

`~/.config/wireplumber/wireplumber.conf.d/60-bluez-dummy-avrcp.conf`

With the following contents:

```conf
monitor.bluez.properties = {
  bluez5.dummy-avrcp-player = true
}
```

Restart WirePlumber:

```bash
systemctl --user restart wireplumber.service
```

Reconnect your Bluetooth headphones.

## Testing

With your multipoint headphones connected to both your laptop and smartphone:

1. Play audio on your laptop.
2. Pause playback on your laptop.
3. Play audio on your smartphone.
4. Pause playback on your smartphone.
5. Resume playback on your laptop.

Audio should return to your laptop without disconnecting either device.

## How it works

AVRCP (Audio/Video Remote Control Profile) is a Bluetooth protocol used to communicate media controls and playback status between devices.

PipeWire includes a built-in dummy AVRCP player that reports playback status based on Bluetooth audio transport activity.

| Bluetooth audio transport | AVRCP status |
|---|---|
| Acquired | PLAYING |
| Released | STOPPED |

These status notifications can help multipoint headphones determine which connected device is actively playing audio.

The configuration applies to all Bluetooth audio devices in your user session.

## Uninstall

Remove the configuration file:

```bash
rm ~/.config/wireplumber/wireplumber.conf.d/60-bluez-dummy-avrcp.conf
```

Restart WirePlumber:

```bash
systemctl --user restart wireplumber.service
```

Reconnect your Bluetooth headphones.

## References

- [PipeWire](https://pipewire.org/)
- [WirePlumber Bluetooth Configuration](https://pipewire.pages.freedesktop.org/wireplumber/daemon/configuration/bluetooth.html)
- [PipeWire Bluetooth Implementation](https://github.com/PipeWire/pipewire/blob/1.6.12/spa/plugins/bluez5/bluez5-dbus.c)
