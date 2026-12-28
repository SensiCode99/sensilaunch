# SensiLaunch

**One button for all your apps.**

SensiLaunch puts a single icon down by your clock. Click it, and a tidy grid pops up with every app you have pinned to your Windows taskbar. Click an app in the grid and it opens. That means your taskbar itself only has to show the apps that are actually running — everything else lives in the grid.

It's one AutoHotkey v2 script. No installer of its own, no build step, nothing running in the background except the script itself.

![License: MIT](https://img.shields.io/badge/license-MIT-green)

## Download

Grab `SensiLaunch.ahk` from the [latest release](https://github.com/SensiCode99/sensilaunch/releases/latest), or just save the file from this repo. Then follow the setup below.

## Requirements

- Windows 10 or 11
- [AutoHotkey v2](https://www.autohotkey.com) — free. SensiLaunch is a script, and AutoHotkey is what runs it.

## Setup (one time only)

1. Install AutoHotkey v2 from [autohotkey.com](https://www.autohotkey.com) (the big download button; click Next through the install).
2. **Double-click `SensiLaunch.ahk`.**
3. Look down by your clock, bottom-right. A new little icon is there. That is SensiLaunch, running.

That's the whole setup.

## How to use it

- **Open the grid:** click the SensiLaunch icon by the clock, or press **Win + `** (the key just above Tab, under Esc).
- **Open an app:** click it in the grid. The grid closes and the app opens — launched through its own taskbar shortcut, so it starts exactly the way it would from the taskbar.
- **Close the grid without opening anything:** press **Esc**, or click anywhere else on the screen.

The grid reads your pinned taskbar apps by itself and sorts them A–Z, so it always matches the apps you already know.

## Make it start with Windows (optional, recommended)

1. Press **Win + R**, type `shell:startup`, and press **Enter**. A folder opens.
2. Right-click `SensiLaunch.ahk` and pick **Copy**.
3. In the Startup folder window, right-click an empty spot and pick **Paste shortcut**.

Done — SensiLaunch now starts every time Windows does.

## After you pin a new app

The grid checks your pins when it starts. Right-click the tray icon and click **Reload app list** and a brand-new pin shows up. (Restarting the computer does the same thing.)

## Turn it off / remove it

Right-click the tray icon → **Exit**. To remove it completely: exit it, and delete the shortcut from the Startup folder if you added one. Nothing else to undo — SensiLaunch never changes your taskbar or any Windows settings.

## Honest notes

- **v1.** This is a small personal tool shared as-is. It was reviewed carefully by hand; expect the occasional rough edge, and please file an issue if you find one.
- **Windows only.** It's an AutoHotkey script; there is no Mac or Linux version.
- A few Microsoft Store app pins don't point at a normal program file. Those can't be read and won't appear in the grid. Everything else shows up.
- Launching runs the pinned shortcut itself, so app arguments and working folders behave the same as launching from the taskbar.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 SensiCode99.

Made by [SensiCode99](https://github.com/SensiCode99) — more free games and tools at [games.sensicode99.com](https://games.sensicode99.com).
