# MyStyle Smart Wardrobe Planner (MVP Slice)

MyStyle is a mobile application that allows users to manage their clothing collection digitally. This version contains the MVP foundations: user registration, login, secure and isolated item creation, updating, photo selection, and deletion.

## Features Included
1. **User Authentication**: Secure Email/Password registration and login powered by Firebase Authentication.
2. **Persistent Login State**: Automatic redirect to the wardrobe home screen if the user is already authenticated.
3. **Dynamic Wardrobe Grid**: A clean 2-column layout showcasing wardrobe items, with search-by-name and category filters.
4. **Cloud Firestore Sync**: Real-time synchronization of the wardrobe items, isolated securely per user.
5. **Firebase Storage Photo Uploads**: Seamless photo uploads from the device gallery. Automatically cleans up photos from storage on item deletion.
6. **Robust Data Security**: Hard data isolation preventing users from reading or writing other users' data.

## Folder Directory Structure
* `source/`: Contains the Flutter source code (`lib`, `android`, configurations).
* `firebase/`: Contains security rules:
  * `firestore.rules`
  * `storage.rules`
* `apk/`: Contains `mystyle_app_v1_2026-06-19.apk` ready for installation on Android 10+.

## How to Install the APK
1. Copy the APK file (`mystyle_app_v1_2026-06-19.apk`) to your Android device running Android 10 or later.
2. Open a File Manager app on your device and navigate to the folder containing the APK.
3. Tap on the APK file. If prompted, enable "Install from Unknown Sources" in settings.
4. Follow the on-screen instructions to complete the installation, then launch **MyStyle**.

## Developer setup & Firebase configuration
To connect this app to your own Firebase project:
1. Replace `lib/firebase_options.dart` with your project's configuration details (or use `flutterfire configure`).
2. Download your `google-services.json` file from your Firebase console and place it at `android/app/google-services.json`.
3. Deploy the security rules provided in `firebase/firestore.rules` and `firebase/storage.rules` to your Firebase project.
4. Run `flutter run` or `flutter build apk --release` to build your custom app binary.
