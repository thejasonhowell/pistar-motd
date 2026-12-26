# Pi-Star MOTD

A green phosphor-style SSH welcome screen for amateur radio operators running **Alpine-based Pi-Star OS**. Log in to your hotspot and see station details, system health and recent radio activity before you type a command.

Created with [OpenAI Codex](https://openai.com/codex/) as a sister project to [Pi-Star LastQSO MQTT](https://github.com/thejasonhowell/pistar-lastqso-mqtt). MOTD gives you a snapshot at login. Run LastQSO when you want to watch contacts as they happen. Each works independently.

[![Pi-Star MOTD in a green SSH terminal showing the N9NDF banner, system health and recent radio activity](docs/welcome.png)](docs/welcome.png)

*Sample login with network and personal details redacted. Select the screenshot to view it full size.*

## What you see

- Your callsign, location, Maidenhead grid, frequency and DMR ID, with a personalized greeting
- Raspberry Pi model, Pi-Star and Alpine versions, CPU temperature in Fahrenheit, load averages, memory and storage bars, uptime and local time
- LAN and Tailscale addresses, Wi-Fi network and signal strength
- Enabled modes, configured display, recent BrandMeister and D-Star link events, P25 and NXDN talkgroup events, and the last station heard when available

The included block lettering spells N9NDF. Other callsigns appear as plain text. Use a UTF-8 terminal at least 72 columns wide. Login output can contain private network details. Redact screenshots before sharing.

## What changes on the hotspot

The installer works only on the account that runs it.

- It creates `~/.pistar-motd/` for the renderer, station settings, rollback script and profile backups.
- It backs up an existing `~/.profile` and appends a marked login hook, or creates the file if absent. The welcome screen runs once per interactive SSH login and returns you to your shell. Scripted commands and file transfers skip it.
- It creates `~/.hushlogin` if absent. This can silence other stock login notices for your account. The system-wide message stays intact.

No root access, radio configuration edits, package installs, service restarts, resident processes or reboot are required. On Pi-Star installations that bind `/data/home` to `/home`, the files persist across reboots.

## Install

Use your normal hotspot account. These commands assume Git is installed. You can also extract the repository ZIP and start inside its directory. The shell must read `~/.profile` and provide SSH session variables. Tested with Dropbear over Tailscale on a Raspberry Pi Zero W running Alpine 3.24.4.

```sh
git clone https://github.com/thejasonhowell/pistar-motd.git
cd pistar-motd
umask 077
cp station.example station.conf
vi station.conf
sh install.sh
```

Use plain ASCII values without quotes and an installed two-part timezone such as `America/Chicago`. Keep your first session open while testing a second SSH login. Keep `station.conf` and backups private.

## Remove or update

```sh
sh ~/.pistar-motd/uninstall.sh
```

The uninstaller restores the original profile or removes the marked hook if you edited the profile later. It removes the empty hush file only if the installer created it. Backups remain under `~/.pistar-backup.*`. To update, uninstall first, then run `git pull --ff-only` and `sh install.sh` in your checkout with your existing station.conf.

## Data sources

BusyBox sh and awk read procfs, sysfs, Pi-Star and Alpine release files, df, ip and iw. Load averages cover 1, 5 and 15 minutes. Storage uses used blocks divided by total blocks. Memory excludes available memory.

MMDVM-Host.ini and MMDVM-Display.ini describe configured modes and display. The local mosquitto_sub client reads retained gateway link events for up to 300 ms. These may be stale and do not prove current connectivity. Last heard uses the latest recognizable compact record in /run/pistar/activity.json and its UTC start time. Active requires an explicit active record under 30 seconds old. Format changes may cause missing fields. No modem polling or external API calls.
