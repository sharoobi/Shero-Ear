# Shero Ear Architecture

## Product Goal

Build an assistive live listening application that can operate in multiple modes:

- phone-to-phone nearby listening
- phone-to-phone remote listening
- receiver to Bluetooth headset or speaker
- reversible sender and receiver roles

The app is not modeled as a Bluetooth-only product. It is modeled as a real-time audio relay system.

## Primary Technical Decisions

### UI and app shell

- Flutter for product UI, setup flow, diagnostics, and session control

### Android native layer

- Kotlin for platform integration
- Native audio routing and communication-device control on Android
- Foreground service for microphone capture and live session continuity

### Transport

- WebRTC as the primary live transport between devices
- Local-first discovery for nearby usage
- TURN fallback for difficult networks

### Bluetooth

- Bluetooth is treated as an output route for the receiver when possible
- Bluetooth is not the core transport between phones

## Layered Design

### Presentation

- onboarding
- session setup
- live session dashboard
- route picker
- diagnostics

### Application

- session orchestration
- role switching
- permission coordination
- reconnect policy
- state transitions

### Domain

- session role model
- connection mode model
- audio route model
- diagnostics model

### Infrastructure

- Android audio engine
- Bluetooth and communication-device routing
- transport clients
- signaling client
- local discovery

## First Milestones

### Milestone 1

- project foundation
- app shell
- architecture docs
- Android permission baseline

### Milestone 2

- microphone capture service
- local playback
- route selection
- Bluetooth output control

### Milestone 3

- phone-to-phone signaling
- one-way live audio session
- sender and receiver flow

### Milestone 4

- diagnostics
- reconnect and resilience
- role switching
- recording as optional feature

### Milestone 5

- two-way talk mode
- echo and feedback controls
- production hardening

## Core Risks

- latency and jitter under unstable Wi-Fi
- device-specific Android routing behavior
- feedback loops when devices are physically close
- manufacturer background restrictions
- Bluetooth endpoint inconsistency across vendors

## Immediate Next Work

- introduce a clean feature/module structure
- add typed app models for roles and connection modes
- add native Android service scaffolding
- define the Flutter to Kotlin bridge contract
