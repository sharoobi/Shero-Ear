# Shero Ear ADB Wireless Autoconnect

This project includes a Windows helper to reconnect wireless-debug Android devices automatically.

Files:

- `tools/connect-android-wireless.ps1`
- `tools/adb-known-endpoints.txt`
- `tools/register-adb-autoconnect-task.ps1`
- `D:\sen\tools\shero-ear-adb-autoconnect.cmd`

What it does:

- locates `adb.exe`
- starts the ADB server
- tries known `IP:PORT` endpoints
- also checks `adb mdns services`
- reconnects wireless devices
- optionally applies `adb reverse tcp:8080 tcp:8080`
- can be wired into Windows startup for automatic reconnects

Register the task:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\register-adb-autoconnect-task.ps1
```

The registration script also writes:

- a Startup-folder launcher
- an `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` entry

Run manually:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\connect-android-wireless.ps1 -ApplyReverse8080
```

Keep `tools/adb-known-endpoints.txt` updated with recent wireless-debug endpoints if the phone advertises a new port.
