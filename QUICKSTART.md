# QuickStart Guide - 5 Minutes ⚡

## 1. Install Flutter
```bash
# macOS (using Homebrew)
brew install flutter

# Verify installation
flutter --version
```

## 2. Clone/Setup Project
```bash
cd ~/Documents/mobileApp/expense_tracker_ai
flutter pub get
```

## 3. Configure Credentials
Edit `.env` file with your SAP AI Core credentials (already included).

## 4. Run the App
```bash
flutter run
```

That's it! 🚀

---

## Core Features (No Configuration Needed)

✅ Add expenses manually  
✅ View today's spending  
✅ See monthly analytics  
✅ Beautiful animations  
✅ Local data storage  

## With AI (Requires .env credentials)

🤖 Auto-categorize expenses  
🤖 Validate amounts  
🤖 Get smart insights  
🤖 Spending recommendations  

## SMS Auto-Detection (Android only)

📱 Grant SMS permission  
📱 App auto-detects transactions  
📱 AI categorizes them  

---

## Folder Structure

```
📦 expense_tracker_ai
├── 📄 pubspec.yaml          ← Dependencies
├── 📄 .env                  ← Credentials (don't share!)
├── 📄 README.md            ← Full documentation
├── 📄 SETUP.md             ← Detailed setup
├── 📁 lib/
│   ├── main.dart           ← App entry point
│   ├── 📁 screens/         ← UI screens
│   ├── 📁 services/        ← API & storage
│   ├── 📁 models/          ← Data structures
│   └── 📁 providers/       ← State management
├── 📁 assets/              ← Images & fonts
└── 📁 android/             ← Android config
    └── app/
        └── src/main/
            └── AndroidManifest.xml  ← Permissions
```

## Next Steps

1. **Add first expense** → Tap "+" button
2. **Check analytics** → Tap "Analytics" tab
3. **Enable SMS** → Go to Settings, enable SMS parsing
4. **Customize categories** → Add your own in Settings

---

## Troubleshooting

**App won't start?**
```bash
flutter clean && flutter pub get && flutter run
```

**Missing dependencies?**
```bash
flutter pub get
flutter pub run build_runner build
```

**AI not working?**
- Check `.env` credentials
- Verify internet connection
- Check SAP AI Core status

---

**You're all set!** Start tracking expenses with AI. 🎉
