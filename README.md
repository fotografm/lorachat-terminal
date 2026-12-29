# lorachat-terminal

A terminal program for chatting over LoRa from a **Linux laptop or desktop**
(Linux Mint 22, Ubuntu 24.04, Debian 12/13) with a radio plugged in by USB:

- a **Heltec WiFi LoRa 32 V3**, or
- a **Heltec WiFi LoRa 32 V4.2**, or
- a **Seeed XIAO ESP32S3 & Wio-SX1262 kit**,

running the **lorachat firmware** from
[fotografm/lorachat](https://github.com/fotografm/lorachat). That firmware
does all the chat work (the screen, commands, channel check before sending,
duty cycle). This program only connects your terminal window to it, sets the
radio's clock, and asks you which radio to use.

The chat is compatible with the **"LoRa" app on the M5Stack CardputerZero**
(Cap LoRa-1262, EU_868: 869.525 MHz, SF12, 125 kHz). It is a public channel:
everyone on the same settings can read every message.

> **Disclaimer:** use this at your own risk. The author cannot be held
> responsible for any damage or for misuse of the radio. Check your local
> rules before transmitting.

## What you need

- Linux Mint 22.x (or Ubuntu/Debian) with Python 3 (already installed on Mint)
- a Heltec V3, V4.2 or XIAO ESP32S3 + Wio-SX1262 **with the lorachat firmware
  already flashed** (see the lorachat repository) and an 868 MHz antenna
- a USB cable that carries data, not only power

Nothing else: the program uses only the Python standard library.

## Install

Download and unpack (no git needed), then run the installer:

```
cd ~/Downloads
wget https://github.com/fotografm/lorachat-terminal/archive/main.tar.gz
tar xzf main.tar.gz
cd lorachat-terminal-main
sudo ./install.sh
```

No GitHub account is needed. At the end the installer prints a check list
(program, menu entry, ModemManager rule, brltty, group dialout, radio port)
with OK or what to do.

**Then log out and log in again** (only the first time), so that the new
group membership below is active.

The installer:

| Does | Why |
|---|---|
| installs `/usr/local/bin/lorachat` | the program |
| adds a **lorachat** entry with icon to the menu | starts it in a terminal window |
| adds you to group **dialout** | only members may open serial ports; without it: "no permission" |
| installs `/etc/udev/rules.d/99-lorachat.rules` | tells **ModemManager** to leave both radios alone. ModemManager (installed on Mint) probes new USB serial ports by sending `AT` commands, and the firmware would transmit them as a chat message |
| removes **brltty** | the Braille display service grabs the Heltec's CP2102 USB serial chip, so `/dev/ttyUSB0` appears and vanishes again. It is only removed if apt would remove nothing else with it; reinstall with `sudo apt install brltty` if you use a Braille display |

To remove everything again: `sudo ./uninstall.sh` (your dialout membership
stays, and brltty is not put back).

## Use

Plug in the radio, then start **lorachat** from the menu, or type `lorachat`
in a terminal. It always asks which radio to use first:

```
lorachat: choose the radio
  1) /dev/ttyACM0       XIAO ESP32S3, Heltec V4.2 or Station G2 (Espressif USB)
  2) /dev/ttyUSB0       Heltec V3 (Silicon Labs CP2102)
  r) rescan    q) quit
Choice [1]:
```

- **Enter** takes the first entry, or type its number.
- **r** looks again (plug the radio in first), **q** quits.
- The radios are recognised by their USB IDs: the Heltec V3 is a
  `/dev/ttyUSB` port; the XIAO, the Heltec V4.2 and the BQ Station G2 are
  `/dev/ttyACM` ports with the same USB ID, so the list cannot tell them apart. Other USB serial
  devices are listed too, marked "not a known lorachat radio".
- `lorachat /dev/ttyACM0` skips the question and opens that port directly.

Then the radio's own chat screen appears: messages at the top, a divider with
radio status, and the line you type at the bottom. Type a message and press
Enter to send it. Commands (typed into the same line):

| Input | Does |
|---|---|
| text + Enter | send to the public channel (max 116 characters) |
| `/r N text` | reply to message #N |
| `/nick NAME` | your nickname, 1-10 characters, kept in the radio |
| `/power DBM` | transmit power -9 to 22 dBm, kept in the radio (a new radio starts at -9) |
| `/cca` | channel check before sending: show, `on`, `off`, or margin `N` dB |
| `/clear` | clear the message list |
| `/help` | list the commands |
| `/exit` | leave lorachat |
| Ctrl+A then Ctrl+X | leave lorachat (also Ctrl+A then x or q) |
| Ctrl+L | redraw (also done automatically when the window size changes) |
| Ctrl+U | clear the typing line |

The radio keeps the last 60 messages, so after you reconnect you see what
arrived in the meantime. The time stamps use the computer's clock, which
lorachat sends to the radio when it starts.

## Troubleshooting

| Message / problem | Fix |
|---|---|
| `no permission to open /dev/tty...` | you are not in group dialout yet: run the installer, then log out and in. Check with `groups` (dialout must be listed) |
| `... is in use (another lorachat or picocom?)` | close the other program (another lorachat window, picocom, Arduino serial monitor) |
| "No radio found" | check the cable (some only charge), plug in, press r; `ls /dev/ttyACM* /dev/ttyUSB*` |
| Heltec: `/dev/ttyUSB0` appears and vanishes | brltty is still installed: `sudo apt remove brltty` |
| `the radio ... has gone` | it was unplugged or restarted: start lorachat again |
| strange text in the chat right after plugging in | the ModemManager rule is missing: run the installer again |
| colours or layout wrong | press Ctrl+L; use a normal terminal window (Mint's Terminal works) |

## Licence

MIT, see [LICENSE](LICENSE). The firmware, the web service and the
CardputerZero app are in [fotografm/lorachat](https://github.com/fotografm/lorachat).
