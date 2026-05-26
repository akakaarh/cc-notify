# cc-notify

Claude Code Windows 桌面通知。利用 Claude Code 的 hook 事件系统，弹出通知并支持点击跳转到终端窗口。

## 功能

- 多事件通知：任务完成、API 错误、工具失败、需要授权
- 点击通知跳转到 Tabby 终端窗口
- 右下角弹窗，8 秒自动消失
- 深色主题，无边框样式

## 前置依赖

- [BurntToast](https://github.com/Windos/BurntToast) PowerShell 模块（可选，当前使用 Windows Forms）
- Node.js（Claude Code 自带）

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
echo '{"message":"测试通知","hook_event_name":"Stop"}' | ~/.claude/notify.sh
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

1. Claude Code 触发 hook 事件，通过 stdin 传入 JSON
2. `notify.sh` 提取事件类型和消息，启动后台 PowerShell 进程
3. PowerShell 创建 Windows Forms 弹窗（右下角、无边框、深色主题）
4. 点击弹窗后，通过 `user32.dll` 的 `SetForegroundWindow` 置顶 Tabby 终端
5. 弹窗 8 秒后自动消失
