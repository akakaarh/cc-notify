#!/bin/bash
# Claude Code notification hook - Windows Toast via BurntToast
# Supports multiple events with "Jump to Terminal" button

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

# Send Toast notification with "Jump to Terminal" button
powershell.exe -Command "
  \$btn = New-BTButton -Content '跳转到终端' -Argument 'cc-notify://focus';
  New-BurntToastNotification -Text '$title', '$msg' -Button \$btn
" 2>/dev/null
