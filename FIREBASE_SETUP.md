# Firebase setup (real backend) — Windows

Do this once. It takes about 15–20 minutes. You need a Google account and internet.

---

## Part A — In the browser (Firebase console)

1. Go to **https://console.firebase.google.com** → **Create a project**.
   Name it `adviseme`. You can turn **Google Analytics off**. Click **Create project**.

2. **Turn on email login**
   Left menu **Build → Authentication → Get started** → tab **Sign-in method** →
   **Email/Password** → switch **Enable** on → **Save**.

3. **Create the database**
   Left menu **Build → Firestore Database → Create database** →
   location **eur3 (europe-west)** → **Start in production mode** → **Create**.

4. **Paste the security rules**
   In Firestore, open the **Rules** tab, delete everything, paste the whole content of
   the file **`firestore.rules`** (in the project folder) → **Publish**.

---

## Part B — On your laptop (one time)

Open **PowerShell** or the VS Code terminal.

5. **Install Node.js** (needed by the Firebase tools): download the **LTS** version from
   https://nodejs.org and install it with the default options. Then **close and reopen VS Code**.

6. Install the Firebase tools and log in:
   ```
   npm install -g firebase-tools
   firebase login
   ```
   A browser window opens — choose the same Google account as in Part A.

   > If PowerShell says *"running scripts is disabled on this system"*, run
   > `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, type `Y`, and try again.

7. Install the FlutterFire tool:
   ```
   dart pub global activate flutterfire_cli
   ```

---

## Part C — Connect the app

In VS Code, open the project folder (the one with `pubspec.yaml`), then in the terminal:

8. ```
   flutter create . --org lb.edu.usek
   flutter pub get
   ```

9. Connect the app to your Firebase project:
   ```
   dart pub global run flutterfire_cli:flutterfire configure --platforms=android
   ```
   Use the arrow keys to choose **adviseme** and press **Enter**.
   It creates `lib/firebase_options.dart` and sets up Android for you.

10. Run on your phone:
    ```
    flutter run --release
    ```

---

## Part D — First sign-in

| Email field | Password | Becomes |
|---|---|---|
| `lea.saleh` | `123456` | student account |
| `doctor` | `123456` | professor account (Dr. Joseph Zalaket) |

- The **first sign-in creates the account** automatically (university emails only).
- The very first sign-in also fills the database with the professors, their office hours,
  and one demo emergency request.
- You can see everything live in the console under **Firestore Database → Data**,
  and the accounts under **Authentication → Users**.

Now install the app on a second phone (`flutter build apk --release`, then send the APK):
book as Lea on one phone, and the meeting appears on the doctor's phone instantly.

---

## How it works

| Collection | What is inside |
|---|---|
| `users` | role (student / professor), name, courses, timetable |
| `professors` | name, office, courses, weekly office hours |
| `taken` | one document per booked slot — the **transaction** that creates it guarantees no double booking (FR-07) |
| `bookings` | topic, note, status — readable only by the student and that professor |
| `emergencies` | requests and the professor's answer |
| `notifications` | in-app alerts, live on every device |

To go back to offline demo data, set `const useFirebase = false;` in `lib/main.dart`.

## Not included (need the paid "Blaze" plan)

- **Photo upload** (Firebase Storage) — the photo button still attaches a demo file name.
- **Push notifications when the app is closed** (Cloud Functions + Messaging). Alerts appear live inside the app.

## Troubleshooting

- **"You are not allowed to do this"** → the rules from step 4 were not published.
- **"No connection to the server"** → check the phone's internet.
- **`firebase_options.dart` not found** → step 9 was not run in the project folder.
- **Forgot a password** → Firebase console → Authentication → Users → ⋮ → Reset password,
  or delete the user and sign in again to recreate it.
