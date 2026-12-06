# BiteFeed

CSCI 3101U Mobile Devices · Fall 2026 · Part 3 Final Project

BiteFeed is a Flutter app for discovering restaurants and sharing short dining reviews. Users can search the restaurant map, post a review with a visit date and star rating, and find liked or saved reviews in their profile.

**Team** — Tamim Moahmmad Arif, Saeem Patel, Matthew MacDonald, Devansh Shah, and An Le.

## Run on Android

Use a physical Android phone with USB debugging enabled or a running Android emulator. Install Flutter with Dart 3.13.3 or later in the Dart 3.x series, and set up the Android SDK. An internet connection is required for sign-in, the feed, the restaurant map, and photo uploads.

From the extracted submission folder, run:

```sh
cd code
flutter doctor
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

Replace `DEVICE_ID` with the Android device ID shown by `flutter devices`, such as `emulator-5554`.

## Firebase and external services

The app uses Firebase project `bitefeed-91565` and Android application ID `com.bitefeed.bite_feed`. The Android build requires `lib/firebase_options.dart` with Android support and the matching `android/app/google-services.json`.

If `lib/firebase_options.dart` is missing, obtain the Android-enabled client configuration from the team. A team member with access to the Firebase project can regenerate it after installing the Firebase and FlutterFire CLIs:

```sh
firebase login
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure \
  --project=bitefeed-91565 --platforms=android
```

Select the existing BiteFeed Android app if prompted. Firebase Email/Password sign-in must be enabled in the project. Evaluators should use the supplied client configuration with the existing services.

- **Firebase Authentication** handles account creation and sign-in. **Cloud Firestore** stores profiles, reviews, likes, and favourites.
- **Explore** fetches restaurant data from the team's [Cloudflare Worker](https://backend-worker.an-le-f2f.workers.dev/). The Worker uses Geoapify. MapLibre displays the results over OpenStreetMap tiles. The evaluator does not need a Geoapify key.
- **Cloudinary** handles optional review photo uploads. Use a non-sensitive test image. Text-only reviews can be tested without uploading a photo.

Private passwords, service-account keys, and paid API secrets should stay out of the submission.

## Evaluator sign-in

On the login screen, choose **Need a sample user? Create an account**. Enter a test email address and a password of at least six characters, then select **Create account**. Keep those credentials for testing sign-out and sign-in during the evaluation.

## What to try

| Feature | Where to find it |
| --- | --- |
| Navigation | Sign in, then switch between **Feed** and **Explore**. Open **Profile** using the person icon on the feed. |
| Restaurant HTTP request | Open **Explore** and wait for the pins. Search for a restaurant by name, select a result to zoom to it, and tap a pin to see its details. |
| Review dialog and pickers | Tap the compose button. Enter a restaurant and review, select a visit date and star rating, and optionally attach a gallery photo. Tap **Post Review**, then pull down to refresh the feed. |
| Likes and saved posts | Tap the heart or bookmark on a review. Open **Profile → Liked Posts** or **Saved Posts** to check the result. |
| Snackbar and notification | Open **Profile → Edit Profile**, change a field, and tap **Save**. The app shows a confirmation snackbar and calls the local notification service. Notification delivery depends on Android permissions. |
| Dark mode | Tap the moon icon on **Login** or **Profile**. The theme applies for the current session. |

## Known limitations

- The app uses Firestore for cloud persistence. The planned SQLite offline cache and persistent theme preference are absent.
- The composer accepts a typed restaurant name and currently saves a placeholder author name. It does not link the review to the signed-in author's profile or a map pin.
- Photos can be selected from the gallery. In-app camera capture and scheduled visit reminders are outside this build.
- Liked Posts requires Firestore permission for the signed-in user's `likedPosts` subcollection. If you see `permission-denied`, ask the team to check the deployed rules.
- The proposal envisioned Google Maps and Places. This build uses MapLibre, OpenStreetMap, and the Geoapify-backed Worker.

## AI-use acknowledgment

OpenAI Codex helped with repository review, UI and dark mode changes, build troubleshooting, and drafting submission documentation. Representative prompts included “i want a better looking ui,” “only ui changes, no backend updates,” and “give me a new readme file that adheres to the requirements. also refer to this doc for information you need.”

OpenAI ImageGen was used for sample food imagery and cuisine marker artwork. Gemini was used to troubleshoot Firestore permissions and Profile stream updates. See the AI-use appendix in the final report under `report/` for the prompt details and sources.
