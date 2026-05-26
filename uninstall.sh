#!/bin/bash
# Uninstall cc-notify: remove notify.sh and hooks from settings.json

set -e

CLAUDE_DIR="$HOME/.claude"
TARGET="$CLAUDE_DIR/notify.sh"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")

# Remove notify.sh
if [ -f "$TARGET" ]; then
  rm "$TARGET"
  echo "Removed $TARGET"
else
  echo "$TARGET not found"
fi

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
