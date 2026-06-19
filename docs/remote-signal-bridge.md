# Shero Ear Remote Signal Bridge

This workspace now includes a lightweight WebSocket signaling server for remote Shero Ear sessions.

## Location

- Server package: `signal_bridge_server/`
- Entrypoint: `signal_bridge_server/bin/server.dart`

## Run

```powershell
cd "D:\sen\after_effects\captures\2026-04-04\Shero Ear\signal_bridge_server"
dart pub get
dart run bin/server.dart --host 0.0.0.0 --port 8080
```

## Endpoints

- `GET /health`
  Returns bridge health and room count.
- `GET /rooms`
  Returns in-memory room summaries for diagnostics.
- `WS /ws`
  WebSocket endpoint for host and join clients.

## Android testing with ADB reverse

When only one Android device is connected through `adb`, forward the relay port:

```powershell
adb reverse tcp:8080 tcp:8080
```

Then set the remote relay URL inside Shero Ear to:

```text
ws://127.0.0.1:8080/ws
```

## Current protocol

- `register_host`
- `join_session`
- `host_registered`
- `join_accepted`
- `joiner_connected`
- `offer`
- `answer`
- `ice`
- `peer_left`
- `error`

## Current scope

- Works as a simple in-memory signaling bridge.
- Suitable for local development, demos, and LAN or `adb reverse` testing.
- Handles signaling only; it does not relay media by itself.
- Cross-network audio still needs a real TURN server for WebRTC media.
- Without TURN, `offer/answer` can succeed while the peer connection still fails at ICE.
- For `Local Wi-Fi`, both phones should stay on the same local subnet whenever possible.
- Not yet production hardened:
  authentication, persistent rooms, TURN credentials, TLS termination, rate limits, and cleanup policy still need a real backend pass.
