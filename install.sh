#!/bin/bash
# Install cc-notify: deploy scripts and configure Claude Code hooks

set -e

CLAUDE_DIR="$HOME/.claude"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
NOTIFY_TARGET="$CLAUDE_DIR/notify.sh"
SEND_TARGET="$CLAUDE_DIR/send-notification.ps1"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")
NOTIFY_WIN=$(cygpath -m "$NOTIFY_TARGET")

# Copy notify.sh
cp "$SCRIPT_DIR/notify.sh" "$NOTIFY_TARGET"
chmod +x "$NOTIFY_TARGET"
echo "Copied notify.sh to $NOTIFY_TARGET"

# Copy send-notification.ps1
cp "$SCRIPT_DIR/send-notification.ps1" "$SEND_TARGET"
echo "Copied send-notification.ps1 to $SEND_TARGET"

# Update hooks in settings.json
node -e "
  const fs = require('fs');
  const s = JSON.parse(fs.readFileSync('$SETTINGS_WIN','utf8'));
  const cmd = '$NOTIFY_WIN';
  s.hooks = {
    Notification: [{ hooks: [{ type:'command', command:cmd, timeout:10 }] }],
    Stop: [{ hooks: [{ type:'command', command:cmd, timeout:10 }] }],
    StopFailure: [{ hooks: [{ type:'command', command:cmd, timeout:10 }] }],
    PermissionRequest: [{ hooks: [{ type:'command', command:cmd, timeout:10 }] }],
    PostToolUseFailure: [{ hooks: [{ type:'command', command:cmd, timeout:10 }] }]
  };
  fs.writeFileSync('$SETTINGS_WIN', JSON.stringify(s,null,2));
  console.log('Updated hooks in settings.json');
"

echo "Done. Restart Claude Code to activate notifications."
