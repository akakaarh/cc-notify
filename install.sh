#!/bin/bash
# Install cc-notify: deploy notify.sh and configure Claude Code hooks

set -e

CLAUDE_DIR="$HOME/.claude"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$CLAUDE_DIR/notify.sh"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")
TARGET_WIN=$(cygpath -m "$TARGET")

# Copy notify.sh
cp "$SCRIPT_DIR/notify.sh" "$TARGET"
chmod +x "$TARGET"
echo "Copied notify.sh to $TARGET"

# Add hooks to settings.json if not already present
if grep -q '"hooks"' "$SETTINGS" 2>/dev/null; then
  echo "hooks already configured in settings.json"
else
  node -e "
    const fs = require('fs');
    const s = JSON.parse(fs.readFileSync('$SETTINGS_WIN','utf8'));
    s.hooks = {
      Notification: [{ hooks: [{ type:'command', command:'$TARGET_WIN', timeout:10 }] }],
      Stop: [{ hooks: [{ type:'command', command:'$TARGET_WIN', timeout:10 }] }]
    };
    fs.writeFileSync('$SETTINGS_WIN', JSON.stringify(s,null,2));
    console.log('Added hooks to settings.json');
  "
fi

echo "Done. Restart Claude Code to activate notifications."
