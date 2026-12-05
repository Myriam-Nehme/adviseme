# AdviseMe on iPhone — guide for the Mac owner

You need: a **Mac**, an **iPhone** with its cable, and a free **Apple ID**.
First time: about 45–60 minutes (mostly downloads). The app uses the same Firebase
database as the Android version, so everyone sees the same live data.

> Free Apple ID limit: the app only installs on iPhones plugged into this Mac,
> and it **stops opening after 7 days** — just repeat step 7 to reinstall.

---

## 1. Install the tools on the Mac (one time)

1. **Xcode** — App Store → search "Xcode" → Get (large download). Open it once and
   accept the license; when asked which platforms, tick **iOS**.
2. **Flutter** — follow https://docs.flutter.dev/get-started/install/macos (iOS section).
   Check with:
   ```
   flutter doctor
   ```
   The **Xcode** line must show ✓. If CocoaPods is missing: `brew install cocoapods`
   (install Homebrew first from https://brew.sh if needed).
3. **Node.js** — download the LTS from https://nodejs.org and install.
4. **Firebase tools** — in Terminal:
   ```
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```
   For `firebase login`, use the Google account that **Lea added to the Firebase project**
   (she does this in Firebase console → ⚙️ Project settings → Users and permissions → Add member → Editor).

## 2. Prepare the project

Unzip the project, then in Terminal go into the `adviseme` folder:
```
cd ~/Downloads/AdviseMe_v5/adviseme
flutter create . --platforms ios,android
flutter pub get
```

## 3. Signing in Xcode (one time)

```
open ios/Runner.xcworkspace
```
In Xcode:
1. Left panel → click **Runner** (blue icon) → target **Runner** → tab **Signing & Capabilities**.
2. **Team** → *Add an Account…* → sign in with your Apple ID → choose **"Your Name (Personal Team)"**.
3. **Bundle Identifier** → change it to something unique, for example
   `lb.edu.usek.adviseme.yourname`
4. Tab **General** → **Minimum Deployments** → set **iOS 15.0**.
5. Close Xcode.

## 4. iOS 15 for Firebase

Open the file `ios/Podfile` in a text editor. Near the top, find:
```
# platform :ios, '13.0'
```
and change it to (remove the `#`):
```
platform :ios, '15.0'
```
Save.

## 5. Connect Firebase for iPhone

```
dart pub global run flutterfire_cli:flutterfire configure --platforms=android,ios
```
Choose the **adviseme** project with the arrow keys → Enter. Accept the defaults.

## 6. Prepare the iPhone (one time)

1. Plug the iPhone into the Mac → on the iPhone tap **Trust** and enter the passcode.
2. iPhone **Settings → Privacy & Security → Developer Mode** → turn on → restart → confirm.
   (Developer Mode appears after step 7 tries once, if it is not there yet.)

## 7. Install the app

```
flutter devices
flutter run --release
```
Pick the iPhone if asked. The first build takes 5–10 minutes.

If the iPhone says **"Untrusted Developer"**: Settings → General →
**VPN & Device Management** → your Apple ID → **Trust**. Then open AdviseMe.

## 8. Sign in

| Email field | Password |
|---|---|
| `lea.saleh` (student) | `123456` |
| `doctor` (professor, Dr. Zalaket) | `123456` |
| your own university username | any password of 6+ characters (creates a student account) |

The iPhone needs internet. The app keeps working without the cable until the 7 days are up.

---

### Common problems

| Problem | Fix |
|---|---|
| `CocoaPods not installed` | `brew install cocoapods`, then run again |
| `requires a higher minimum iOS deployment version` | Do steps 3.4 and 4 (iOS 15.0) |
| `No profiles for 'com.example.adviseme' were found` | Step 3.3: use a unique Bundle Identifier |
| `firebase_options.dart` has no iOS / `DefaultFirebaseOptions have not been configured for ios` | Run step 5 again |
| "You are not allowed to do this" in the app | The Firestore rules are not published (Lea's Firebase console) |
| App won't open after a week | Free Apple ID limit — plug in and run step 7 again |
