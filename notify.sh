#!/bin/bash
# Claude Code notification hook - Windows Toast via BurntToast
# https://github.com/Windos/BurntToast

msg=$(cat | node -e "
  let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{
    try{const j=JSON.parse(d);console.log((j.message||'Claude Code 通知').slice(0,200))}
    catch(e){console.log('Claude Code 通知')}
  })
")

msg="${msg//\'/\'\'}"

powershell.exe -Command "New-BurntToastNotification -Text 'Claude Code', '$msg'" 2>/dev/null
