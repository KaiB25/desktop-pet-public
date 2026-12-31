# Desktop Pet

Desktop Pet is a floating companion for Windows 11, built with PowerShell and WPF. All four built-in characters are drawn in code using vector graphics.

![Bubbly Axolotl showing several expressions](docs/preview_axolotl.png)

## Features

- **Four pets.** Choose Flame Tofu, Grumpy Ghost, Bubbly Axolotl, or Wukong. Each has its own expressions, idle animations, and way of speaking.
- **Shortcut launcher.** Click your pet to fan out your app icons. Click `+` to add a shortcut or right-click an icon to remove it.
- **Magnifier.** Pin an area of the screen and move your pet to another monitor to keep an eye on it while you work. Use the mouse wheel to zoom.
- **Window dodging.** When the active window covers your pet, it moves to a nearby open spot. It randomly chooses to run, teleport, dash with a trail of light and sparks, or jump through a fiery portal. If the window fills the screen, your pet moves to another monitor when available. Right-click to turn this feature on or off.
- **Visibility.** Right-click to keep your pet on top of other windows or show it only when you return to the desktop.
- **Options panel.** Right-click to choose a pet, adjust its size, or switch between English and Vietnamese. Drag an empty area of the panel to move it.
- **Customizable button.** The round button beneath your pet shows the VS Code logo and opens your latest Claude chat by default. In the options panel, you can assign it to chat, shortcuts, the magnifier, reminders, a timer, or an app from the launcher.
- **Reminders, timers, and calendars.** Connect Google Calendar through an iCal link or use Hmm-management. Recurring calendar events are supported. Use the arrows on the side of the panel to switch between active items. Events that start at the same time share a single notification.
- **Low battery alerts.** Get alerts at 20% and 10% for Logitech wireless mice and keyboards, Corsair VOID/HS70 headsets, and Bluetooth devices whose battery levels Windows reports. Check battery levels in the options panel.
- **Alert sounds.** A timer rings until you click **OK** or 30 seconds pass. Reminders and calendar alerts sound once and repeat once after a minute if you haven't clicked **OK**. Adjust the volume or mute alerts in the options panel.
- **Chat and voice input.** Ask Claude questions in read-only mode or use quick commands such as `timer 25 min render` and `remind me at 3pm call client`.

## Installation

Desktop Pet requires **Windows 11** and **PowerShell 7**. The Windows PowerShell 5.1 version included with Windows is unsupported.

1. Open Terminal and run `winget install Microsoft.PowerShell` to install PowerShell 7.
2. Download Desktop Pet using either method below.
   - Clone the repository with `git clone https://github.com/KaiB25/desktop-pet-public.git`.
   - Select **Code > Download ZIP** on GitHub and extract the archive. Review downloaded scripts before running them.
3. Double-click `Mo Pet.vbs`. Your pet should appear in the lower-right corner of the screen after a few seconds.

**Start with Windows.** Press `Win + R`, enter `shell:startup`, and create a shortcut to `Mo Pet.vbs` in the folder that opens.

**Update.** Quit Desktop Pet and run `git pull` in the project folder. If you downloaded a ZIP, replace the old files with the new ones and keep your existing `data.json`. Then relaunch the app.

**Uninstall.** Quit Desktop Pet, delete its folder, and remove its shortcut from `shell:startup`. Desktop Pet makes no changes to the Windows registry.

### Optional dependencies

| Feature | Requirements |
|---|---|
| Chat | Install the [Claude Code CLI](https://code.claude.com/docs) and sign in using the `claude` command. |
| Voice input | Install `ffmpeg` and Python, then run `pip install faster-whisper`. For faster transcription on NVIDIA GPUs, also run `pip install nvidia-cublas-cu12 nvidia-cudnn-cu12`. The first use downloads a large speech recognition model. |

**Pet missing?** Open PowerShell 7 in the project folder and run `pwsh -STA -File pet.ps1` to see any error messages. Make sure the `art/` folder is present.

## Usage notes

- **Controls.** Drag your pet to move it. Click to open shortcuts, double-click to open your latest Claude chat in VS Code, or right-click to open options or quit.
- **Reminders and timers only trigger while Desktop Pet is running.** Missed alerts appear the next time you launch it. Use a backup reminder for important events.
- **Screen capture.** While the magnifier is open, both the pet and the magnifier are hidden from screenshots and screen recordings.
- **Chat.** Questions go to Claude through your account and count toward your usage limits. Claude can read files, search the web, and ask Desktop Pet to open links, files, or folders automatically. Only use it with content you trust.
- **Voice input.** Speech is transcribed locally. Desktop Pet sends the transcript to Claude unless it recognizes a quick command.
- **Battery readings.** Desktop Pet only reads battery data. Unsupported devices and devices that are turned off won't appear. Readings may vary by a few percentage points.
- Desktop Pet is provided as is, without warranty. Use it at your own risk.

## Project files

| File | Purpose |
|---|---|
| `pet.ps1` | Main window, graphics, animations, timer panel, and chat |
| `launcher.ps1` | Shortcut launcher |
| `magnifier.ps1` | Screen magnifier |
| `place.ps1` | Window dodging and always-on-top behavior |
| `blink.ps1` | Teleport effect |
| `dash.ps1` | Electric dash and fiery portal effects |
| `ships.ps1` | Sailboats on the timer panel |
| `options.ps1` | Options panel |
| `i18n.ps1` | Vietnamese translations |
| `wukong.ps1` | Wukong vector artwork |
| `heroes.ps1` | Optional character pack loader |
| `art/galaxy.py` | Generates the galaxy background for the fiery portal (`art/galaxy.png`) |
| `sound.ps1` | Alert sounds |
| `battery.ps1` | Read-only battery monitoring for wireless devices |
| `native.cs`, `native.ps1` | C# interface to Windows APIs, compiled automatically into `bin/` on first launch |
| `lib.ps1` | Time parsing, quick commands, and calendar logic independent of the UI |
| `stt.py` | Speech-to-text transcription |
| `test.ps1` | Test suite. Run `pwsh -File test.ps1`. |

### Preview the interface

Run `pwsh -STA -File pet.ps1 -Demo -DemoSkin axo` to preview Bubbly Axolotl. Replace `axo` with `tofu`, `ghost`, or `wukong` to preview another pet.

Other demo modes include `options`, `neon`, `mini`, `launch`, `lens`, `clicks`, `edges`, and `place`. Screenshots are saved to `%TEMP%\pet_demo_*.png`.

## Optional integrations

**Hmm-management** is off by default. To connect, open the options panel and enter the HTTPS URL of a trusted server and a read-only token for that server. Enter `off` in the token field to disconnect.

**Private character packs.** Place the `private-pack` folder next to `pet.ps1` and run `pwsh -STA -File pet.ps1 -PrivatePack`. Character packs contain PowerShell code, so only use packs you have reviewed. The default launcher loads only the four built-in pets.

## Personal data

Desktop Pet creates `data.json` at runtime. The file is **excluded from Git by `.gitignore`**. It contains your reminders, private calendar link, and access token. The token is encrypted using your Windows account. The calendar link is stored in plain text.

**Never share this file or upload it to GitHub.** If it becomes exposed, reset your private iCal link in Google Calendar and generate a new token.

## License

The source code is available under the [MIT License](LICENSE). The license excludes separately installed character packs and third-party trademarks.
