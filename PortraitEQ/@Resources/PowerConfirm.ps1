param([ValidateSet("Sleep","Shutdown")][string]$Action)

Add-Type -AssemblyName System.Windows.Forms

# Invisible TopMost owner ensures the confirmation popup always appears in front
$owner = New-Object System.Windows.Forms.Form
$owner.TopMost = $true
$owner.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$owner.ShowInTaskbar = $false
$owner.WindowState = [System.Windows.Forms.FormWindowState]::Minimized

if ($Action -eq "Shutdown") {
    $msg   = "Are you sure you want to shut down your PC?"
    $title = "Confirm Shutdown"
    $icon  = [System.Windows.Forms.MessageBoxIcon]::Warning
} else {
    $msg   = "Are you sure you want to put your PC to sleep?"
    $title = "Confirm Sleep"
    $icon  = [System.Windows.Forms.MessageBoxIcon]::Question
}

$res = [System.Windows.Forms.MessageBox]::Show(
    $owner,
    $msg,
    $title,
    [System.Windows.Forms.MessageBoxButtons]::YesNo,
    $icon,
    [System.Windows.Forms.MessageBoxDefaultButton]::Button2
)
$owner.Dispose()

if ($res -eq [System.Windows.Forms.DialogResult]::Yes) {
    if ($Action -eq "Shutdown") {
        Start-Process "shutdown.exe" -ArgumentList "/s /t 0" -WindowStyle Hidden
    } else {
        [System.Windows.Forms.Application]::SetSuspendState('Suspend', $false, $false) | Out-Null
    }
}