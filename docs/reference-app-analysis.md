# Reference App Analysis

## Device Findings

The connected device exposed two relevant reference apps during ADB inspection:

- `superhearing.app`
- `com.spyear.superhearing.app`

Artifacts collected locally:

- `D:\sen\device_analysis\2026-04-18\current_screen.png`
- `D:\sen\device_analysis\2026-04-18\superhearing_screen.png`
- `D:\sen\device_analysis\2026-04-18\superhearing_recorder.png`
- `D:\sen\device_analysis\2026-04-18\superhearing_settings.png`

## What The Older App Does

Package: `com.spyear.superhearing.app`

- Very old Android baseline: `targetSdk=28`
- Simple microphone monitor pattern
- Single large power button
- Global output volume control
- Five-band equalizer
- Recorder shortcut
- No evidence of real device-to-device session architecture

Conclusion:

This app is a classic "super hearing" or mic booster design. It is useful only as a UX baseline for quick controls, not as an architectural reference.

## What The Newer App Does

Package: `superhearing.app`

- Newer Android baseline: `targetSdk=34`
- Uses `FOREGROUND_SERVICE_MICROPHONE`
- Adds a more polished dashboard layout
- Includes equalizer and manual recording
- Includes trigger recording by sound threshold
- Includes email-oriented automation ideas

Observed product structure:

- Live listening toggle
- Audio volume and booster controls
- Five-band equalizer
- Recorder tab
- Trigger settings:
  - threshold in dB
  - trigger interval
  - optional trigger recording
  - optional trigger notification

Conclusion:

This app is more mature than the older one, but it still behaves like a single-device listening utility. It is not a true low-latency relay system between two phones.

## What Shero Ear Should Keep

- Large, immediate live-session controls
- Fast access to gain and equalizer
- A dedicated diagnostics area instead of hidden settings
- Optional recording as a secondary capability, not the main product

## What Shero Ear Should Avoid

- Positioning itself as a mic booster only
- Treating Bluetooth as the main transport between phones
- Burying core connectivity state under recorder-oriented menus
- Mixing core listening flow with ad-style or utility-style UX

## Product Direction

Shero Ear should be designed as a session-based remote listening platform with:

- sender and receiver roles
- phone-to-phone live audio
- Bluetooth and wired output routing
- local discovery plus remote connectivity
- structured diagnostics and reconnect behavior
