# cc-notify

Claude Code Windows Toast 通知。利用 Claude Code 的 hook 事件系统 + BurntToast 模块，弹出桌面通知并支持点击跳转到终端窗口。

## 功能

- 多事件通知：任务完成、API 错误、工具失败、需要授权
- 点击通知按钮跳转到终端窗口
- 自定义协议 `cc-notify://` 实现窗口置顶

## 前置依赖

- [BurntToast](https://github.com/Windos/BurntToast) PowerShell 模块
- Node.js（Claude Code 自带）

安装 BurntToast：

```powershell
Install-Module -Name BurntToast -Force -Scope CurrentUser
```

## 安装

```bash
bash install.sh
```

安装后重启 Claude Code 生效。

## 卸载

```bash
bash uninstall.sh
```

## 测试

```bash
# 测试通知（带跳转按钮）
echo '{"message":"测试通知","hook_event_name":"Stop"}' | ~/.claude/notify.sh

# 测试终端窗口跳转
powershell.exe -ExecutionPolicy Bypass -File ~/.claude/focus.ps1
```

## 通知事件

| 事件 | 触发时机 | 通知标题 |
|---|---|---|
| `Notification` | 需要关注 | Claude Code |
| `Stop` | 任务结束 | Claude Code |
| `StopFailure` | API 错误（限流/认证/服务器） | Claude Code - 错误 |
| `PermissionRequest` | 需要授权工具调用 | Claude Code - 需要授权 |
| `PostToolUseFailure` | 工具执行失败 | Claude Code - 工具失败 |

## 工作原理

1. Claude Code 触发 hook 事件时，通过 stdin 传入 JSON（包含 `hook_event_name`、`message`、`session_id` 等）
2. `notify.sh` 提取事件类型和消息，调用 BurntToast 发送 Toast 弹窗，附带"跳转到终端"按钮
3. 点击按钮触发 `cc-notify://focus` 协议，Windows 调用 `focus.ps1`
4. `focus.ps1` 用 `user32.dll` 的 `SetForegroundWindow` 找到并置顶终端窗口
