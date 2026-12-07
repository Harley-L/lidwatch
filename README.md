# lidwatch

Make your MacBook **sleep and lock the moment you close the lid** — even with an
external display connected (i.e. disable clamshell mode).

`lidwatch` is a tiny (~60 lines of C) background program that subscribes to
macOS's lid open/close notification from IOKit. When the lid closes it:

1. Runs `pmset displaysleepnow`: displays go dark and the screen locks instantly.
2. Runs `pmset sleepnow`: the Mac then goes to sleep.

It's event-driven, not polling: **0% CPU while idle**, no processes started every
few seconds, and it reacts immediately.

## Install

Requires macOS and the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/Harley-L/lidwatch.git
cd lidwatch
./install.sh
```

That's it. `lidwatch` starts now and at every login, and launchd restarts it if
it ever exits. No `sudo` needed.

### Recommended: lock immediately

For the screen to lock the instant the lid closes, set
**System Settings → Lock Screen → "Require password after screen saver begins or
display is turned off" → Immediately**. The installer tells you if this isn't set.

## Uninstall

```sh
./uninstall.sh
```

## Check it's running

```sh
launchctl print gui/$(id -u)/com.local.lidwatch | grep state
```

Errors (if any) go to `~/Library/Logs/lidwatch.log`.

## What gets installed

| Path | Purpose |
|---|---|
| `~/.local/bin/lidwatch` | The compiled program |
| `~/Library/LaunchAgents/com.local.lidwatch.plist` | Starts it at login, keeps it alive |
| `~/Library/Logs/lidwatch.log` | Error log |

## Notes

- After the screen locks, macOS itself takes a few seconds to complete system
  sleep (it lingers ~5 s after display-off). The screen is already locked by then.
- To use clamshell mode temporarily, stop it with
  `launchctl bootout gui/$(id -u)/com.local.lidwatch` and start it again with
  `./install.sh`.
- Inspired by [noclamshell](https://github.com/pirj/noclamshell), which does the
  same job by polling.

## License

MIT
