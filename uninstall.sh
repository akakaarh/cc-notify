#!/bin/bash
# Uninstall cc-notify: remove scripts and hooks from settings.json

set -e

CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")

# Remove scripts
for f in notify.sh send-notification.ps1 focus.ps1; do
  target="$CLAUDE_DIR/$f"
  if [ -f "$target" ]; then
    rm "$target"
    echo "Removed $target"
  fi
done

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

# Unregister cc-notify:// protocol if it exists
powershell.exe -Command "
  \$regPath = 'HKCU:\Software\Classes\cc-notify';
  if (Test-Path \$regPath) {
    Remove-Item -Path \$regPath -Recurse -Force;
    Write-Host 'Unregistered cc-notify:// protocol'
  }
" 2>/dev/null

echo "Done. Restart Claude Code to deactivate notifications."
