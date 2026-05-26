#!/bin/bash
# Install cc-notify: deploy scripts, register protocol, configure hooks

set -e

CLAUDE_DIR="$HOME/.claude"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
NOTIFY_TARGET="$CLAUDE_DIR/notify.sh"
FOCUS_TARGET="$CLAUDE_DIR/focus.ps1"
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_WIN=$(cygpath -m "$SETTINGS")
NOTIFY_WIN=$(cygpath -m "$NOTIFY_TARGET")
FOCUS_WIN=$(cygpath -m "$FOCUS_TARGET")

# Copy notify.sh
cp "$SCRIPT_DIR/notify.sh" "$NOTIFY_TARGET"
chmod +x "$NOTIFY_TARGET"
echo "Copied notify.sh to $NOTIFY_TARGET"

# Copy focus.ps1
cp "$SCRIPT_DIR/focus.ps1" "$FOCUS_TARGET"
echo "Copied focus.ps1 to $FOCUS_TARGET"

# Register cc-notify:// protocol in Windows registry (user-level)
powershell.exe -Command "
  \$regPath = 'HKCU:\Software\Classes\cc-notify';
  New-Item -Path \$regPath -Force | Out-Null;
  Set-ItemProperty -Path \$regPath -Name '(Default)' -Value 'URL:cc-notify Protocol';
  Set-ItemProperty -Path \$regPath -Name 'URL Protocol' -Value '';
  \$cmdPath = \$regPath + '\shell\open\command';
  New-Item -Path \$cmdPath -Force | Out-Null;
  Set-ItemProperty -Path \$cmdPath -Name '(Default)' -Value 'powershell.exe -ExecutionPolicy Bypass -File \"$FOCUS_WIN\" \"%1\"';
  Write-Host 'Registered cc-notify:// protocol'
"

# Update hooks in settings.json (always overwrite to ensure all events are configured)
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
