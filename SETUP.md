# Complete Setup Guide

## Step 1: Environment Variables

Create/update `.env` file with your SAP AI Core credentials:

```env
AICORE_CLIENT_ID=sb-xxx|aicore!xxx
AICORE_CLIENT_SECRET=xxx
AICORE_AUTH_URL=https://your-auth-url/oauth/token
AICORE_BASE_URL=https://your-base-url
AICORE_RESOURCE_GROUP=default
CLAUDE_MODEL=claude-sonnet
APP_ENV=production
```

**Security Note**: Never commit `.env` to git. Add to `.gitignore`:
```
.env
.env.local
.env.*.local
```

## Step 2: Android Configuration

### Add SMS Permissions (android/app/src/main/AndroidManifest.xml)

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.READ_SMS" />
    <uses-permission android:name="android.permission.RECEIVE_SMS" />
    <uses-permission android:name="android.permission.INTERNET" />
    
    <application>
        <!-- Your app config -->
    </application>
</manifest>
```

### Build Configuration (android/app/build.gradle)

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        targetSdkVersion 34
        minSdkVersion 21
    }
}
```

## Step 3: iOS Configuration

### Add SMS Permissions (ios/Runner/Info.plist)

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to read your messages for expense tracking</string>
```

### Build Settings

- Deployment Target: iOS 11.0+
- Pod dependencies auto-installed via Flutter

## Step 4: Flutter Setup

```bash
# Ensure Flutter is on latest stable
flutter upgrade

# Get dependencies
flutter pub get

# Build Hive adapters & JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run

# For release build
flutter build apk --release    # Android
flutter build ios --release    # iOS
```

## Step 5: Testing SMS Integration

### Android Testing
```bash
# Send mock SMS via adb
adb shell am start -a android.intent.action.SENDTO -d sms:+1234567890 \
  --es sms_body "Payment of ₹500 for UPI transaction at Amazon"
```

### iOS Testing
Use Xcode simulator's SMS simulation or test manually

## Step 6: Verify Installation

Run the app and check:

1. ✅ **Splash screen** loads without crashes
2. ✅ **Home screen** shows greeting based on time
3. ✅ **Add Expense** screen opens smoothly
4. ✅ **Analytics** tab renders pie chart
5. ✅ **Settings** loads all options
6. ✅ **Manual expense** can be added
7. ✅ **AI analysis** works (with valid credentials)

## Optional: Firebase Integration

To add crash reporting:

```bash
flutterfire configure
```

Update `pubspec.yaml`:
```yaml
firebase_core: ^2.24.0
firebase_crashlytics: ^3.3.0
```

## Development Commands

```bash
# Hot reload
flutter run

# Debug mode with profiling
flutter run --profile

# Release build
flutter run --release

# Generate coverage report
flutter test --coverage

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Lint check
flutter pub run lints

# Watch mode (rebuilds on changes)
flutter run -v
```

## Troubleshooting Common Issues

### Issue: "No module named flutter_dotenv"
**Solution:**
```bash
flutter pub get
flutter pub run build_runner build
```

### Issue: "Hive type not registered"
**Solution:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: SMS permission denied
**Solution:**
1. Go to Settings > Permissions
2. Grant SMS read permission
3. Restart app

### Issue: AI API authentication fails
**Solution:**
1. Verify `.env` credentials are correct
2. Check token expiry (should auto-refresh)
3. Ensure network connectivity

### Issue: App crashes on launch
**Solution:**
```bash
flutter clean
rm -rf pubspec.lock
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

## Performance Tips

### Optimize for Low-End Devices
```dart
// Reduce animation duration
flutter run --dart-define=ANIMATION_DURATION=100
```

### Monitor Performance
```bash
flutter run --profile
# Open DevTools: http://localhost:9100
```

### Database Optimization
- Backup Hive database periodically
- Export data to JSON monthly
- Keep expense count < 100,000 for optimal performance

## Building for Production

### Android Release APK
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-app.apk
```

### Android App Bundle (Google Play)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### iOS IPA
```bash
flutter build ios --release
# Archive in Xcode for distribution
```

## Deployment Checklist

- [ ] Remove debug logs
- [ ] Update version number
- [ ] Update .env with production credentials
- [ ] Test on multiple devices
- [ ] Check battery consumption
- [ ] Verify offline functionality
- [ ] Create backup mechanism
- [ ] Set up monitoring
- [ ] Document known issues

## Support

For issues or questions:
1. Check logs: `flutter logs`
2. Run diagnostics: `flutter doctor`
3. Review GitHub issues
4. Contact support team

---

**Last Updated**: March 9, 2026
