#!/bin/bash
# Uninstall cc-notify: remove scripts, unregister protocol, remove hooks

set -e

CLAUDE_DIR="$HOME/.claude"
NOTIFY_TARGET="$CLAUDE_DIR/notify.sh"
FOCUS_TARGET="$CLAUDE_DIR/focus.ps1"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")

# Remove notify.sh
if [ -f "$NOTIFY_TARGET" ]; then
  rm "$NOTIFY_TARGET"
  echo "Removed $NOTIFY_TARGET"
else
  echo "$NOTIFY_TARGET not found"
fi

# Remove focus.ps1
if [ -f "$FOCUS_TARGET" ]; then
  rm "$FOCUS_TARGET"
  echo "Removed $FOCUS_TARGET"
else
  echo "$FOCUS_TARGET not found"
fi

# Unregister cc-notify:// protocol from Windows registry
powershell.exe -Command "
  \$regPath = 'HKCU:\Software\Classes\cc-notify';
  if (Test-Path \$regPath) {
    Remove-Item -Path \$regPath -Recurse -Force;
    Write-Host 'Unregistered cc-notify:// protocol'
  } else {
    Write-Host 'cc-notify:// protocol not found in registry'
  }
"

# Remove hooks from settings.json
if [ -f "$SETTINGS" ] && grep -q '"hooks"' "$SETTINGS"; then
  node -e "
    const fs = require('fs');
    const s = JSON.parse(fs.readFileSync('$SETTINGS_WIN','utf8'));
    delete s.hooks;
    fs.writeFileSync('$SETTINGS_WIN', JSON.stringify(s,null,2));
    console.log('Removed hooks from settings.json');
  "
else
  echo "No hooks found in settings.json"
fi

echo "Done. Restart Claude Code to deactivate notifications."
