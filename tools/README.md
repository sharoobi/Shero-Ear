# Sharoobi ADB Wireless QR Auto Connect

Single-file Windows launcher for Android Wireless Debugging over ADB.

This project is built for one job:

- detect `adb` automatically
- detect `Python` automatically
- offer guided install choices when dependencies are missing
- try reconnecting already-paired devices first
- open a QR helper when pairing is needed
- connect automatically after the QR scan

Created and branded by [sharoobi](https://github.com/sharoobi).

## Why This Exists

Android wireless debugging often breaks the flow in small but annoying ways:

- `adb` is installed but not in `PATH`
- `Python` is missing
- the laptop is on the wrong network interface
- the phone is already paired, but only needs `connect`
- the user wants a single `.bat` file, not a toolchain setup project

This launcher wraps the common recovery path into one interactive script.

## Main File

- [`CONNECT_PHONE_QR.bat`](./CONNECT_PHONE_QR.bat)

That file is the product.

## Features

- Single-file `.bat` launcher
- Detects `adb` from:
  - `PATH`
  - `ANDROID_SDK_ROOT`
  - `ANDROID_HOME`
  - common Windows Android SDK locations
  - common `APK Editor Studio` locations
- Detects `py` or `python`
- Auto-installs missing dependencies through `winget` when available
- Allows manual path entry when auto-detection fails
- Uses `adb mdns services` to find wireless debug endpoints
- Attempts direct reconnect before asking for QR pairing
- Opens QR pairing helper only when needed
- Saves the last successful wireless endpoint in [`adb-known-endpoints.txt`](./adb-known-endpoints.txt)
- Includes branded terminal header for release-style presentation

## Requirements

- Windows
- Android device with `Wireless debugging`
- Phone and laptop on the same Wi-Fi or hotspot
- `winget` is recommended for the smoothest first-run setup

## First Run

1. Run [`CONNECT_PHONE_QR.bat`](./CONNECT_PHONE_QR.bat).
2. If `adb` is missing, choose the install option or enter the path manually.
3. If `Python` is missing, choose the install option or enter the path manually.
4. If the device is already paired, the launcher will try to connect immediately.
5. If pairing is needed, a QR helper window opens.
6. On the phone go to:

   `Settings > Developer options > Wireless debugging > Pair device with QR code`

7. Scan the QR code.
8. The launcher watches for the new ADB endpoint and connects automatically.

## What The Script Does

### Reconnect Flow

If the phone is already paired, the launcher:

1. starts `adb`
2. checks `mDNS`
3. tries discovered `_adb-tls-connect._tcp` endpoints
4. confirms the device through `adb devices`

### Pairing Flow

If no paired device is available, the launcher:

1. makes sure `adb-wifi-py` exists
2. opens a QR helper window
3. waits for the phone to advertise a wireless debug endpoint
4. runs `adb connect` automatically

## Auto-Install Choices

If dependencies are missing, the launcher shows numeric choices such as:

- install Android SDK Platform-Tools with `winget`
- install Python with `winget`
- install `adb-wifi-py`
- enter a manual path
- quit safely

This keeps the tool useful across different laptops without hardcoding one user profile.

## Troubleshooting

### Phone does not connect after scan

- Keep the phone open on the `Wireless debugging` page.
- Make sure the laptop and phone are on the same hotspot or Wi-Fi.
- Disconnect wired Ethernet if Windows keeps preferring the wrong interface.
- Toggle `Wireless debugging` off and on once, then run the script again.

### `adb` is installed but not detected

- Use the manual path option.
- Or set `ANDROID_SDK_ROOT` / `ANDROID_HOME`.

### `winget` install fails

- Use the manual path option.
- Or install dependencies yourself and rerun the launcher.

### Device was paired before but will not reconnect

- Open `Wireless debugging`
- confirm the laptop is still trusted under paired devices
- rerun the script so it can discover the fresh endpoint

## Notes

- Android wireless debugging endpoints change. The script does not assume a fixed port.
- The launcher prefers direct reconnect before QR pairing because that is faster and cleaner.
- The QR step is only used when needed.

## Safety

- The script does not modify system files permanently.
- It only adjusts the current session flow and optional dependency installs.
- Temporary runtime files are cleaned up after execution.

## License

MIT. See [LICENSE](./LICENSE).

## Credits

- Android Platform Tools / ADB
- `adb-wifi-py`
- Project packaging and branding by [sharoobi](https://github.com/sharoobi)
