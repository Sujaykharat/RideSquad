# RideSquad 🏍️

**RideSquad** is a production-grade safety and real-time tracking application built for motorcyclists. It enables riders to create or join group sessions, track everyone on a live map, and provides advanced automated safety features like Crash Detection and SOS broadcasting.

---

## 📸 Screen Gallery

| **Home Dashboard** | **Live Map Tracking** | **Safety Settings** |
|:---:|:---:|:---:|
| ![Home](screenshots/HomeScreen.jpeg) | ![Maps](screenshots/Maps.jpeg) | ![Safety](screenshots/SafetySetting.jpeg) |

| **Create Ride** | **Join Ride** | **Ride Analytics** |
|:---:|:---:|:---:|
| ![Create](screenshots/CreateRide.jpeg) | ![Join](screenshots/JoinRide.jpeg) | ![Analytics](screenshots/RideAnalytics.jpeg) |

| **SOS Popup** | **SMS Alerts** | **Ride History** |
|:---:|:---:|:---:|
| ![SOS](screenshots/SoSalert.jpeg) | ![SMS](screenshots/SmSalert.jpeg) | ![History](screenshots/RideHistory.jpeg) |

---

## 🚀 Key Features

### 📡 Real-Time Tracking
- **Live Location Sync**: Sub-200ms latency tracking using Firebase Realtime Database.
- **Group Map**: See every member of your squad on a specialized dark-themed map (Carbon Style).
- **Rider Separation Alerts**: Proactively notifies the group if someone falls more than 500m behind.

### 🛡️ Advanced Safety System
- **Crash Detection**: Uses the device's accelerometer and GPS speed to detect high-impact accidents.
- **Auto-SOS**: If a crash is detected and the rider doesn't respond to the "Are you OK?" prompt within 10 seconds, a group-wide SOS is triggered automatically.
- **Emergency SMS**: Instantly opens a native SMS composer with your GPS coordinates for selected emergency contacts.
- **Local Notifications**: Receive SOS alerts even when the app is in the background.

### 📊 Ride Analytics & History
- **Automated Archiving**: Every ride is saved upon completion with detailed stats (Distance, Avg Speed, Duration).
- **Career Stats**: Track your total rides, cumulative distance, and ride hours directly on your profile.
- **Member Records**: See exactly who was in your squad for every past ride.

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (3.44.0 stable)
- **State Management**: [Riverpod](https://riverpod.dev/) (StateNotifier & Providers)
- **Database**: 
  - **Cloud Firestore**: User profiles, Ride History, SOS broadcasts.
  - **Realtime Database**: High-speed GPS telemetry.
- **Maps**: [Google Maps Flutter](https://pub.dev/packages/google_maps_flutter)
- **Hardware**: `sensors_plus` (Accelerometer), `geolocator` (GPS).
- **Architecture**: Feature-first structure with Repository Pattern for clean data separation.

---

## ⚙️ Setup & Installation

1. **Clone the repo:**
   ```bash
   git clone https://github.com/Sujaykharat/RideSquad.git
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Firebase Configuration:**
   - Create a project on the [Firebase Console](https://console.firebase.google.com/).
   - Add an Android app and download `google-services.json`.
   - Enable **Google Sign-In**, **Firestore**, and **Realtime Database**.

4. **Add Google Maps API Key:**
   - Get a key from the [Google Cloud Console](https://console.cloud.google.com/).
   - Add it to `android/app/src/main/AndroidManifest.xml`.

5. **Run the app:**
   ```bash
   flutter run
   ```

---

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.
