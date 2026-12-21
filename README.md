# Khata Pro — Cash &amp; Expense (খাতা) Flutter App

All-in-one personal &amp; business **Cash &amp; Expense (খাতা)** mobile application built with **Flutter 3.50 / Dart 3.14** and ready for automated Android APK builds on GitHub Actions.

## ✨ Key Features Included
- **4 Selectable Home Layouts** (switch anytime inside Settings):
  1. **Modern Fintech Bento Hub**
  2. **Digital Khata Ledger**
  3. **Quick-Log Calculator First** (working expression evaluator!)
  4. **Multi-Khata Command Deck** (Personal / Business / Home / Event + add custom)
- **People Payouts / প্রদান খাতা (Not Baki)**: Dedicated recipient directory, full payment history, Bulk Multi-Person Pay, deduct-from-cash balance toggle, purpose categories, and individual PDF payment slips.
- **Baki / Udhar Credit Ledger**: Receivable (`পাবো`) &amp; Payable (`দেবো`) tracked cleanly separate from direct payouts.
- **Daily Finance &amp; Analytics**: Custom donut chart (Expenses, People Payouts, Bills, Savings), Monthly Budgets, Savings Goals, and Recurring Bills tracker.
- **In-App Appearance &amp; Theme Picker**: Dark / Light / AMOLED preview cards, Follow System Theme toggle, 4 Accent Colors (Emerald, Ocean Blue, Royal Violet, Amber Gold), and instant **EN / বাংলা** toggle.
- **Security**: 4-Digit PIN Lock (default PIN: `1234`, changeable in Settings) + Biometric/Fingerprint unlock (`local_auth`).
- **Google Account Sign-In &amp; Cloud Backup**: Header sync badge, `google_sign_in` v7 + Drive `appDataFolder` REST upload/download with SHA-256 checksum verification, snapshot restore history, plus an **Offline Preview Account** mode so you can test the entire flow before registering SHA-1.
- **Offline JSON Backup / Restore &amp; PDF Statement Export** (with Noto Sans Bengali font fallback).

---

## 🚀 Build Android APK via GitHub Actions (No PC Needed!)

1. Create a **new repository** on GitHub (e.g., `khata_pro`).
2. Upload **all extracted files from this ZIP** (make sure the hidden `.github/workflows/build_apk.yml` file is included!).
3. Or push via Git / Termux:
   ```bash
   git init
   git add .
   git commit -m "Initial Khata Pro Flutter app"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/khata_pro.git
   git push -u origin main
   ```
4. Open the **Actions** tab on GitHub → select **Build Android APK**.
5. After ~3–4 minutes, download **`khata_pro-release-apk`** from **Artifacts**, unzip, and install `app-release.apk` on your Android phone!

### বাংলা নির্দেশিকা (সংক্ষেপে)
১. GitHub-এ একটি নতুন রিপোজিটরি তৈরি করুন।
২. ZIP আনজিপ করে সব ফাইল আপলোড করুন (`.github/workflows/build_apk.yml` যেন অবশ্যই থাকে)।
৩. GitHub-এর **Actions** ট্যাবে গিয়ে **Build Android APK** সম্পন্ন হওয়া পর্যন্ত ৩–৪ মিনিট অপেক্ষা করুন।
৪. **Artifacts** থেকে `khata_pro-release-apk` ডাউনলোড করে ফোনে ইনস্টল করুন।

---

## 🔐 Optional: Real Google Drive Cloud Backup Setup
The app works 100% offline immediately (including Demo Preview Sign-In). To enable **real Google Drive AppData sync**:
1. Go to [Google Cloud Console](https://console.cloud.google.com/) and create a project.
2. Enable **Google Drive API**.
3. Configure **OAuth Consent Screen** and add scope: `https://www.googleapis.com/auth/drive.appdata`.
4. Create an **Android OAuth Client ID** using package name `com.khata.khata_pro` and your APK's **SHA-1 fingerprint**.
5. Optionally create a **Web OAuth Client ID** and pass it via `BackupService.webServerClientId` in `lib/services/backup_service.dart` (or via `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`).
