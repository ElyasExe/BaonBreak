# Connecting BaonBreak to Firebase

BaonBreak uses Firebase for accounts (email + password) and to store each
student's purchases and settings. Until this is done, the app shows a
"Firebase is not set up yet" screen. It takes about 10 minutes.

## 1. Create the project

1. Go to <https://console.firebase.google.com> and sign in with your Google account.
2. **Create a project**, for example `baonbreak`. Google Analytics is optional; you can turn it off.

## 2. Turn on email sign-in

1. In the left menu: **Build → Authentication → Get started**.
2. **Sign-in method** tab → **Email/Password** → turn on the first switch → **Save**.

## 3. Create the database

BaonBreak uses **Realtime Database** (not Firestore).

1. **Build → Realtime Database → Create Database**.
2. Pick a location close to you (for the Philippines, Singapore `asia-southeast1`).
3. Choose **Start in locked mode** → **Enable**.
4. Copy the database address shown at the top of the Data tab
   (like `https://<project>-default-rtdb.asia-southeast1.firebasedatabase.app`).
   It goes in `databaseURL` in step 5.
5. Open the **Rules** tab, replace everything with the contents of
   [`database.rules.json`](database.rules.json), and click **Publish**
   (or run `npx.cmd --yes firebase-tools@15 deploy --only database`).
   These rules make sure each student can only see their own purchases.

## 4. Register the apps and copy their settings

In **Project settings** (gear icon) → **General** → **Your apps**:

**Web app** (used by the web version and Windows):
1. Click the **</>** icon, give it a nickname (e.g. `BaonBreak web`), **Register app**.
2. You'll see a `firebaseConfig = { ... }` block. Copy these values:
   `apiKey`, `authDomain`, `projectId`, `storageBucket`, `messagingSenderId`, `appId`.

**Android app**:
1. Click **Add app → Android**.
2. **Android package name:** `com.baonbreak.app` (must match exactly).
3. **Register app**, then **Download google-services.json** and save it in
   `D:\System\BaonBreak\android\app\`. Skip the remaining SDK steps
   (click **Next** until **Continue to console**). The Android App ID and
   API key are inside that file (`mobilesdk_app_id` and `current_key`).

## 5. Put the values in the app

Open [`lib/firebase_options.dart`](lib/firebase_options.dart) and replace the
values with yours, including `databaseURL` from step 3. Then:

```powershell
cd D:\System\BaonBreak
D:\flutter\bin\flutter.bat run -d chrome
```

These values only identify your project; they are not passwords. They are
safe to keep in the app. The database rules above are what protect the data.

### Alternative: let FlutterFire fill it in

If you have Node.js installed:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,web
```

This overwrites `lib/firebase_options.dart` with your values automatically.
