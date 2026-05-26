#!/bin/bash
# Claude Code notification hook - Windows Toast via BurntToast
# Click notification to jump to terminal window

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PS_SCRIPT="$SCRIPT_DIR/send-notification.ps1"

# Read full JSON from stdin
json=$(cat)

# Extract fields via node
read -r event msg <<< $(echo "$json" | node -e "
  let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{
    try{
      const j=JSON.parse(d);
      const event=j.hook_event_name||'unknown';
      let msg=j.message||'';
      if(!msg&&j.tool_input) msg=JSON.stringify(j.tool_input).slice(0,200);
      if(!msg) msg='Claude Code 通知';
      msg=msg.slice(0,200);
      process.stdout.write(event+' '+msg);
    }catch(e){process.stdout.write('unknown Claude Code 通知')}
  })
")

# Set title based on event type
case "$event" in
  StopFailure)        title="Claude Code - 错误" ;;
  PermissionRequest)  title="Claude Code - 需要授权" ;;
  PostToolUseFailure) title="Claude Code - 工具失败" ;;
  *)                  title="Claude Code" ;;
esac

# Escape single quotes for PowerShell
msg="${msg//\'/\'\'}"
title="${title//\'/\'\'}"

# Launch notification as background process (Windows Forms, auto-closes)
PS_SCRIPT_WIN=$(cygpath -m "$PS_SCRIPT")
powershell.exe -Command "Start-Process powershell -ArgumentList '-ExecutionPolicy Bypass -File \"$PS_SCRIPT_WIN\" -Title \"$title\" -Message \"$msg\"' -WindowStyle Hidden" 2>/dev/null
