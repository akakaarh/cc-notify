# cc-notify

Claude Code Windows Toast 通知。利用 Claude Code 的 Notification/Stop hook 事件，通过 BurntToast 模块弹出 Windows 桌面通知。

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
echo '{"message":"测试通知"}' | ~/.claude/notify.sh
```

## 工作原理

Claude Code 在触发 `Notification`（需要关注）和 `Stop`（任务结束）事件时，会通过 stdin 传入 JSON 数据。`notify.sh` 提取其中的 `message` 字段，调用 BurntToast 发送 Windows Toast 弹窗。
