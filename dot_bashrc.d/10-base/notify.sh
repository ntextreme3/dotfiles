# Show a Windows notification after a delay, without blocking the shell.
# WSL only. Usage: notify-in 25m "stretch"   (delay is anything `sleep` takes)
notify-in() {
    local delay="$1"
    shift
    local message="$*"

    (
        sleep "$delay"

        printf '%s' "$message" |
        powershell.exe -NoProfile -Command '
            Add-Type -AssemblyName System.Windows.Forms
            Add-Type -AssemblyName System.Drawing

            $message = [Console]::In.ReadToEnd()
            $displayMs = 5000

            $n = New-Object System.Windows.Forms.NotifyIcon
            $n.Icon = [System.Drawing.SystemIcons]::Information
            $n.Visible = $true

            $n.ShowBalloonTip(
                $displayMs,
                "WSL",
                $message,
                [System.Windows.Forms.ToolTipIcon]::Info
            )

            Start-Sleep -Milliseconds ($displayMs + 1000)
            $n.Dispose()
        '
    ) &
}
