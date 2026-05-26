# focus.ps1 - Find and focus the terminal window running Claude Code
# Called via cc-notify:// protocol handler when user clicks Toast notification button

param(
    [string]$Argument = ""
)

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);
}
"@

$SW_RESTORE = 9

# Find terminal process by name, prioritizing Tabby
$terminalNames = @("Tabby", "WindowsTerminal", "Hyper", "Alacritty", "WezTerm", "cmd", "powershell")

foreach ($name in $terminalNames) {
    $proc = Get-Process -Name $name -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } |
            Select-Object -First 1

    if ($proc) {
        $hWnd = $proc.MainWindowHandle

        # Restore if minimized
        if ([Win32]::IsIconic($hWnd)) {
            [Win32]::ShowWindow($hWnd, $SW_RESTORE)
        }

        [Win32]::SetForegroundWindow($hWnd)
        exit 0
    }
}

# Fallback: try to find any process with a terminal-like title
$proc = Get-Process | Where-Object {
    $_.MainWindowHandle -ne [IntPtr]::Zero -and
    ($_.MainWindowTitle -match "cmd|powershell|bash|Terminal|Tabby|Clink")
} | Select-Object -First 1

if ($proc) {
    $hWnd = $proc.MainWindowHandle
    if ([Win32]::IsIconic($hWnd)) {
        [Win32]::ShowWindow($hWnd, $SW_RESTORE)
    }
    [Win32]::SetForegroundWindow($hWnd)
    exit 0
}

exit 1
