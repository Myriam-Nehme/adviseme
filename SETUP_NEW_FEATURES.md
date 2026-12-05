# Setup for the new features (do once)

Run from the `adviseme` folder after copying the new files.

## 1. Packages
```
flutter pub get
```

## 2. android/app/build.gradle.kts
Inside `android { ... }`:
```kotlin
    compileSdk = 37            // replace: compileSdk = flutter.compileSdkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true      // add this line
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        minSdk = 23            // replace: minSdk = flutter.minSdkVersion
        multiDexEnabled = true // add this line
        ...
    }
```
At the very end of the file:
```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

## 3. android/app/src/main/AndroidManifest.xml
Just under `<manifest ...>`:
```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```
Inside `<application ...>`, before `</application>`:
```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

## 4. iOS only (needs a Mac): ios/Runner/Info.plist, inside <dict>
```xml
<key>NSCameraUsageDescription</key>
<string>Take a photo of a document to share with your professor.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Choose a photo to share with your professor.</string>
```

## 5. Firebase console
- Firestore > Rules: paste the new `firestore.rules` and Publish.
- Professors: Firestore > Data > professors > (a professor) > add field
  `emails` (type array) with their university email(s). That email then opens
  the professor interface (FR-01). `doctor@net.usek.edu.lb` keeps working.

## 6. Run
```
flutter clean
flutter pub get
flutter run --release
```
