# BiteFeed

BiteFeed is a Flutter app for discovering restaurants and sharing bite-sized dining reviews. The feed supports 250-character reviews, one to five stars, a visit date, and an optional meal photo. Explore connects restaurants to reviews, bookmarks, directions, nearby search, and visit reminders.

## Run the local demo

Install Flutter 3.50.1 with Dart 3.14 and run:

```sh
flutter pub get
flutter run -d chrome
```

Choose **Try local demo**. Explore uses sample Toronto venues and an OpenStreetMap basemap. Reviews, follows, likes, and bookmarks persist on the device. Android and iOS use SQLite. The browser uses Shared Preferences. Map tiles require an internet connection. The demo has its own local identity and data.

## Review and discovery features

- Open **Comments** on a review to read or add a reply. Cloud sessions receive live replies from signed-in diners. Demo replies stay on the device.
- In **Explore**, pan to a missing restaurant and use **Add a restaurant**. Enter its name and street address, then select **Review this place** from the new pin. Community locations are shared in cloud sessions and stay on the device in the demo.
- The live feed shows a dismissible notice when a newer review from another diner arrives during your session.
- In **Profile**, use the sun or moon button to switch between light and dark mode. The app remembers your choice on that device.

## Firebase setup

1. Register a Firebase app for each target platform. Enable Email/Password and Google in Authentication. For Android Google sign-in, add the appropriate signing SHA fingerprints. For web, add the deployment host to Authentication's authorized domains. For iOS, configure the reversed OAuth client ID URL scheme for Google sign-in.
2. Create a Firestore database. Apply the repository rules and index settings using `firebase deploy --only firestore --project YOUR_PROJECT`.
3. Create an untracked `firebase-config.local.json` with the platform's client configuration.

```json
{
  "FIREBASE_PROJECT_ID": "your-project-id",
  "FIREBASE_API_KEY": "your-client-api-key",
  "FIREBASE_APP_ID": "your-platform-app-id",
  "FIREBASE_SENDER_ID": "your-sender-id",
  "PLACES_ENDPOINT": "https://your-places-service.run.app"
}
```

Run `flutter run --dart-define-from-file=firebase-config.local.json`. With the repository’s native Firebase configuration, you can also run `flutter run --dart-define=USE_NATIVE_FIREBASE=true` on Android or iOS. Use the explicit client configuration for web. Omitting `PLACES_ENDPOINT` uses the existing Whitby directory and OpenStreetMap for signed-in users. Configure the endpoint and Maps SDK together to enable Google Places and geocoding. Sign in with an account from the Firebase project or choose **Create account**. To provision an evaluator account, use the command below with Node 24.12 or later, Firebase Admin application default credentials, and the desired account values supplied through the environment. Share the account credentials through the course's designated channel.

```sh
cd backend
npm ci
node seed-evaluator.js
```

The seeder reads `FIREBASE_PROJECT_ID`, `EVALUATOR_EMAIL`, and `EVALUATOR_PASSWORD`. Run it with `FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099` for local account provisioning.

## Google Maps and Places

Use platform-restricted Maps SDK keys and a separate server key for Places API (New) and Geocoding API. Enable the APIs on a billing-enabled Google Cloud project.

- **Android** supports API level 24 and above. Set `MAPS_ANDROID_KEY` in your Gradle user properties or set the `ORG_GRADLE_PROJECT_MAPS_ANDROID_KEY` environment variable, then rebuild.
- **iOS** supports iOS 16 and above. Add the `BiteFeedMapsKey` string to your app's Info.plist and rebuild.
- **Web** requires a Maps JavaScript API script in `web/index.html` before Flutter bootstraps. Use an HTTP referrer-restricted browser key, for example `<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_WEB_KEY"></script>`.

The app sends Firebase ID tokens to the Places service. The service checks the token before making REST calls for restaurant text search, nearby search, geocoding and place details. For local use, run `npm start` in `backend/` with `GOOGLE_PLACES_API_KEY` and `FIREBASE_PROJECT_ID` set. Set `ALLOWED_ORIGINS` to a comma-separated list of exact browser origins, such as `http://localhost:3000`. `PORT` defaults to 3000. Android emulator clients reach the host at `10.0.2.2`.

### Cloud Run deployment

Create a Secret Manager secret named `bitefeed-places-key` and grant the Cloud Run service account access to it. From the repository root, run:

```sh
gcloud run deploy bitefeed-places \
  --source backend \
  --project YOUR_CLOUD_PROJECT \
  --region northamerica-northeast1 \
  --service-account YOUR_SERVICE_ACCOUNT \
  --allow-unauthenticated \
  --set-env-vars FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT \
  --set-secrets GOOGLE_PLACES_API_KEY=bitefeed-places-key:latest
```

Cloud Run allows requests from the app, and the Places endpoints require Firebase authentication. Set `ALLOWED_ORIGINS` on the service for browser clients. Verify `/health`, then use the Cloud Run URL as `PLACES_ENDPOINT`. The same Dockerfile can run locally with `docker build -t bitefeed-places backend`.

## Architecture and checks

- **Flutter and go_router** provide a persistent navigation shell for Feed, Explore, and Profile.
- **PostService** keeps review and account state in sync with Firestore. Native SQLite stores the latest 50 cached reviews and user-specific saved data. Review photos are resized and capped at 150 KB before upload.
- **PlacesService** calls the Cloud Run service for live venue metadata. Saved places retain a label and place ID locally so the list remains available offline. Live directions and hours require connectivity.
- **NotificationService** schedules a local reminder three hours after the user marks a saved venue as visited. Android delivers inexact reminders and may defer them under battery restrictions.

```sh
flutter analyze
flutter test
npm --prefix backend test
firebase emulators:exec --only auth,firestore --project demo-bitefeed 'node backend/firestore-smoke.js'
```

The Flutter app can connect to the same emulators using `--dart-define=FIREBASE_PROJECT_ID=demo-bitefeed --dart-define=FIREBASE_API_KEY=emulator --dart-define=FIREBASE_APP_ID=1:123:web:abcd --dart-define=FIREBASE_SENDER_ID=123 --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1` on web. Use `10.0.2.2` and a matching native app ID for an Android emulator. Firebase CLI requires Java for the Firestore emulator.

See the [final overview](docs/FINAL_PROJECT_OVERVIEW.md), [test report](docs/FINAL_TEST_REPORT.md), [UML diagrams](docs/BiteFeed.drawio), [proposal](Project%20Proposal/CSCI%203101U%20Project%20Proposal%20%28BiteFeed%29.pdf), and [licensing status](LICENSE.md).
