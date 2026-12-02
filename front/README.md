# langwij

## Build and install the APK

From `front/`, with the device connected over USB debugging:

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
