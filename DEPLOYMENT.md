# Deployment

## Firebase
```bash
flutterfire configure
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## Android
1. Add `google-services.json` to `android/app/`.
2. Set min SDK to 23 in `android/app/build.gradle`.
3. Build:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```

## iOS
1. Add `GoogleService-Info.plist` to `ios/Runner` via Xcode.
2. Update `ios/Runner/Info.plist` with URL schemes for Google Sign-In.
3. Build:
   ```bash
   cd ios && pod install && cd ..
   flutter build ios --release
   ```

## Web
```bash
flutter build web --release
firebase deploy --only hosting
```
