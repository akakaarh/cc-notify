param(
    [string]$Title = "Claude Code",
    [string]$Message = "通知"
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class WinFocus {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
}
'@

$form = New-Object System.Windows.Forms.Form
$form.Text = $Title
$form.Size = New-Object System.Drawing.Size(360,100)
$form.StartPosition = 'Manual'
$form.TopMost = $true
$form.FormBorderStyle = 'None'
$form.BackColor = [System.Drawing.Color]::FromArgb(40,40,40)
$form.ForeColor = [System.Drawing.Color]::White
$form.ShowInTaskbar = $false
$form.Opacity = 0.95

# Position at bottom-right corner
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form.Location = New-Object System.Drawing.Point(
    ($screen.Width - $form.Width - 20),
    ($screen.Height - $form.Height - 20)
)

$label = New-Object System.Windows.Forms.Label
$label.Text = "$Title`n$Message"
$label.Location = New-Object System.Drawing.Point(15,10)
$label.Size = New-Object System.Drawing.Size(330,45)
$label.ForeColor = [System.Drawing.Color]::White
$label.Font = New-Object System.Drawing.Font('Segoe UI',10)
$form.Controls.Add($label)

$form.Add_Click({
    $proc = Get-Process -Name 'Tabby' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if ($proc) {
        if ([WinFocus]::IsIconic($proc.MainWindowHandle)) { [WinFocus]::ShowWindow($proc.MainWindowHandle, 9) }
        [WinFocus]::SetForegroundWindow($proc.MainWindowHandle)
    }
    $form.Close()
})

$label.Add_Click({
    $proc = Get-Process -Name 'Tabby' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if ($proc) {
        if ([WinFocus]::IsIconic($proc.MainWindowHandle)) { [WinFocus]::ShowWindow($proc.MainWindowHandle, 9) }
        [WinFocus]::SetForegroundWindow($proc.MainWindowHandle)
    }
    $form.Close()
})

# Auto-close after 8 seconds
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 8000
$timer.Add_Tick({ $form.Close(); $timer.Stop() })
$timer.Start()

$form.ShowDialog() | Out-Null
