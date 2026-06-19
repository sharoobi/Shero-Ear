# 🎧 Shero Ear

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/license-MIT-blue.svg?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20Web-lightgrey.svg?style=for-the-badge)](#)

**Shero Ear** is a professional-grade, real-time live listening, remote microphone, and assistive audio relay application. Designed to act as a digital hearing aid / assistive listening device (ALD), it streams high-fidelity, ultra-low latency audio from a sender's microphone to any receiver (headphones, Bluetooth earpieces, or another device) over local networks (LAN) or the Internet.

Whether you need to hear a presenter clearly in a noisy lecture hall, stream TV audio directly to your earbuds without waking others, or use your phone as an assistive listening device, **Shero Ear** provides the ultimate real-time audio experience.

---

## ✨ Key Features

| Feature | Description |
| :--- | :--- |
| ⚡ **Ultra-Low Latency** | Powered by WebRTC (`flutter_webrtc`) to deliver audio in near-zero latency, avoiding echoing and lip-sync issues. |
| 🛜 **LAN Mode (No Internet Needed)** | Direct peer-to-peer audio transmission over local Wi-Fi. Perfect for offline settings, classrooms, and home entertainment. |
| 🌍 **Internet Relay Mode** | Stream audio across different networks over the internet, facilitated by a custom companion WebSockets Signaling Bridge Server. |
| 🎚️ **DSP & Hearing Enhancements** | Dynamic equalizer adjustment (5 bands: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz), voice focus (noise suppression), and Master Gain Db boost. |
| 💙 **Bluetooth Assist** | Advanced routing profile optimized for wireless Bluetooth earbuds and speakers, featuring customized latency control. |
| 🔄 **Flexible Connection Roles** | Run as a **Sender** (microphone input), **Receiver** (audio output/playbox), or in **Duplex Mode** (two-way talkback intercom). |
| 💻 **Cross-Platform Compatibility** | Universal Flutter app running seamlessly on Android, iOS, Windows, macOS, Linux, and Web browsers. |

---

## 🏗️ Architecture & Tech Stack

```mermaid
graph TD
    subgraph Client [Shero Ear Flutter App]
        Mic[Microphone Input] --> DSP[DSP Engine: EQ & Voice Focus]
        DSP --> RTC_Conn[WebRTC Connection]
        RTC_Conn --> Output[Audio Output / Bluetooth]
    end
    
    subgraph Signaling [Connection Bridge]
        Local_WS[Local WebSocket Server]
        Remote_WS[Dart Signal Bridge Server]
    end

    RTC_Conn <-->|Signaling Handshake| Local_WS
    RTC_Conn <-->|Signaling Handshake| Remote_WS
    RTC_Conn <===>|WebRTC Peer-to-Peer Data / Audio Channel| Other_Peer[Remote Peer]
```

### Technical Stack
* **Frontend Client:** Flutter (Dart)
* **Real-time Engine:** WebRTC (`flutter_webrtc`) for P2P audio streaming
* **Signaling Servers:**
  * **Local:** Embedded WebSocket server for LAN-based handshakes
  * **Remote:** A lightweight standalone Dart WebSocket Server (`signal_bridge_server`) for global handshakes
* **Audio DSP:** Built-in 5-band Equalizer, Master Gain control, Voice Focus profile filter.

---

## 🚀 Quick Start

### 📱 1. Client App (Flutter)

To run the client application on your local machine or mobile devices:

1. **Prerequisites:** Make sure you have [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
2. **Clone the repository:**
   ```bash
   git clone https://github.com/sharoobi/Shero-Ear.git
   cd Shero-Ear
   ```
3. **Install dependencies:**
   ```bash
   flutter pub get
   ```
4. **Run the app:**
   * Android/iOS/Desktop:
     ```bash
     flutter run
     ```
   * Web:
     ```bash
     flutter run -d chrome
     ```

---

### 🌐 2. Companion Signaling Server (`signal_bridge_server`)

For Internet Relay mode, you can spin up the companion signaling server on any local computer or VPS:

1. **Navigate to the server directory:**
   ```bash
   cd signal_bridge_server
   ```
2. **Fetch dependencies:**
   ```bash
   dart pub get
   ```
3. **Run the server:**
   ```bash
   dart bin/server.dart --host 0.0.0.0 --port 8080
   ```
   The server will start listening at `ws://0.0.0.0:8080/ws`. It also exposes basic status endpoints:
   * **Health Check:** `http://localhost:8080/health`
   * **Room Status:** `http://localhost:8080/rooms`

---

## ⚙️ Hearing & DSP Customization

Shero Ear includes a built-in DSP Engine designed to enhance speech intelligibility:
* **Voice Focus:** Filters out background ambient noise and isolates human voice frequencies.
* **5-Band Equalizer:** Finetune frequency amplification to match your hearing curve:
  * **60 Hz / 230 Hz:** Adjusts low-end body and deep tones.
  * **910 Hz / 3.6 kHz:** Isolates and boosts speech presence and clarity.
  * **14 kHz:** Controls high-end clarity.
* **Master Gain (dB):** Clean digital amplification for soft sounds.

---

## 🛠️ Tools & Scripts

The project includes pre-configured utility scripts under `/tools` to speed up wireless debugging:
* `adb-wireless-qr-pair.ps1` / `.bat`: Instantly pair your Android device via QR code for wireless debugging.
* `connect-android-wireless.ps1`: Automates connecting your development device over Wi-Fi.

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps to contribute:
1. Fork the Project.
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`).
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`).
4. Push to the Branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

---

## 📝 License

Distributed under the MIT License. See `LICENSE` for more information.

---

## ⭐ Support & Give a Star!

If you find this project useful, or if it helps you in any way, please **give it a star on GitHub**! It helps others discover the project and keeps us motivated to add more features.

[⭐ Star this Repository](https://github.com/sharoobi/Shero-Ear)
