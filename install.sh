#!/bin/bash
# Build lidwatch and install it as a per-user LaunchAgent.
set -euo pipefail

LABEL="com.local.lidwatch"
BIN_DIR="$HOME/.local/bin"
BIN="$BIN_DIR/lidwatch"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/lidwatch.log"
DOMAIN="gui/$(id -u)"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

if ! xcrun --find clang >/dev/null 2>&1; then
  echo "clang not found. Install the Xcode Command Line Tools first:"
  echo "  xcode-select --install"
  exit 1
fi

echo "==> Building lidwatch"
mkdir -p "$BIN_DIR" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
xcrun clang -O2 -Wall -framework IOKit -framework CoreFoundation \
  -o "$BIN" "$SRC_DIR/lidwatch.c"

echo "==> Installing LaunchAgent ($PLIST)"
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$LABEL</string>
	<key>ProgramArguments</key>
	<array>
		<string>$BIN</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>KeepAlive</key>
	<true/>
	<key>ProcessType</key>
	<string>Background</string>
	<key>StandardErrorPath</key>
	<string>$LOG</string>
</dict>
</plist>
PLIST
plutil -lint "$PLIST" >/dev/null
launchctl bootstrap "$DOMAIN" "$PLIST"

sleep 1
if launchctl print "$DOMAIN/$LABEL" 2>/dev/null | grep -q "state = running"; then
  echo "==> lidwatch is running."
else
  echo "!! lidwatch did not start. Check $LOG"
  exit 1
fi

LOCK=$(sysadminctl -screenLock status 2>&1 || true)
if ! echo "$LOCK" | grep -q "immediate"; then
  echo
  echo "Tip: your Mac does not ask for a password immediately after sleep."
  echo "To lock instantly on lid close, set System Settings > Lock Screen >"
  echo "'Require password after screen saver begins or display is turned off' to 'Immediately'."
fi
