
# 📡 TRTC SwiftUI Live Broadcast Demo (iOS)

A simple **iOS SwiftUI demo project** using Tencent TRTC SDK to implement:

- 🎥 Live broadcasting (camera → room)
- 👀 Audience live viewing
- 🔁 Auto reconnect support
- 📶 Basic network status handling
- 📱 SwiftUI + UIKit integration

---

## 🚀 Features

### Broadcaster (Anchor)
- Start live video broadcast
- Push camera + microphone stream
- TRTC LIVE room mode

### Audience (Viewer)
- Join live room
- Render remote video stream
- Auto attach video on user publish

### System
- Connection status callbacks
- Reconnect handling
- Error logging
- Simple architecture for learning

---

## 🧱 Tech Stack

- Swift 5
- SwiftUI
- UIKit (for video rendering)
- Tencent TRTC SDK (`TXLiteAVSDK_TRTC`)

---

## 📦 Installation

### 1. Install CocoaPods
```bash
pod install
