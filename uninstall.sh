#!/bin/bash
# Stop lidwatch and remove everything install.sh created.
set -uo pipefail

LABEL="com.local.lidwatch"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" \
      "$HOME/.local/bin/lidwatch" \
      "$HOME/Library/Logs/lidwatch.log"
echo "lidwatch removed."
