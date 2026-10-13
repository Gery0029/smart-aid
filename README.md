# Smart Aid 🏥

**AI-powered medical assistant built for Chinhoyi University of Technology (CUT) students.**

## 📥 Download

**[Download Smart Aid v1.1.0 (APK)](https://github.com/Gery0029/smart-aid/releases/latest)**

---

## Features

- 🧠 **AI Symptom Checker** — Describe your symptoms, get AI-generated health guidance (Groq / Llama 3.3 70B)
- 🚑 **First Aid Assistant** — Step-by-step emergency instructions with illustrations for 8 common situations
- 💊 **Medication Tracking** — Add, view, and delete medications with reminder scheduling
- 📋 **Medical History** — Store personal medical records plus an automatic activity log
- 🧮 **BMI Calculator** — Quick body mass index check with category guidance
- 💡 **Daily Health Tips** — A new health tip every day
- 🔒 **Fingerprint Lock** — Optional biometric lock for app privacy
- 📞 **Emergency Dialer** — One-tap calling for Zimbabwe emergency numbers (994, 995, 993, 999)
- 🏥 **CUT Health Centre** — Campus clinic contact info built in
- 🌙 **Dark Mode** — Full light/dark theme support
- 👤 **User Accounts** — Local signup/login with SHA-256 password hashing

## Tech Stack

- **Framework:** Flutter (Dart) — Android + iOS from one codebase
- **AI:** Groq API (Llama 3.3 70B)
- **Database:** SQLite via `sqflite`
- **Auth:** Local accounts with `crypto` (SHA-256)
- **Storage:** `shared_preferences`
- **Notifications:** `flutter_local_notifications`
- **Biometrics:** `local_auth`

## Getting Started (for developers)

### Prerequisites
- Flutter SDK 3.47+
- Android Studio with Android SDK 36+
- Git

### Setup

1. **Clone the repo:**
   ```bash
   git clone https://github.com/Gery0029/smart-aid.git
   cd smart-aid