# BiteFeed final test report

**Run date** December 2, 2026

**Environment** Flutter 3.50.1 / Dart 3.14, Linux, Chromium at 390 × 844, Node 24, Firebase Auth and Firestore emulators

| Area | Check | Result |
| --- | --- | --- |
| Static analysis and build | `flutter analyze` and `flutter build web --no-wasm-dry-run` | Passed. The web build serves its bundled CanvasKit assets. |
| Review and navigation | Widget tests cover required fields, publishing a four-star review, restoring a bookmarked review after signing in again, and the following filter. | Passed. |
| Integration | Chromium connected to the Firebase emulators, created an account, published a review, found it in Profile, signed out, signed back in, and loaded the review again. | Passed. |
| Authentication and authorization | Auth and Firestore emulators exercised password sign-in, authenticated reads, forged author rejection, like ownership, and private profile access. | Passed. Evaluator seeding also succeeded on the emulator and preserved the existing account on rerun. |
| Database | Firestore rules accepted a valid review and rejected a 251-character body and a zero-star rating. | Passed. |
| Places API | Node tests exercised token checks, CORS preflight, bad coordinates, restaurant text and nearby search, geocoding, and place details. Google responses were stubbed. | Passed. |
| Backend container | Docker image built using the Cloud session CA. The running container returned HTTP 200 for health and HTTP 401 for an unauthenticated Places request. | Passed. |
| Offline data | Widget tests recovered a saved review and bookmark after recreating the session. Chromium searched for a sample venue, saved it, posted a venue review, and recovered both items after reloading with external requests blocked. | Passed. The local web server remained reachable. Native SQLite requires a device run. |
| Performance | A warmed local Docker service handled 50 sequential health requests. Cold Chromium launch reached the demo feed in about 1.6 seconds on the test machine. | Local health latency was 1.14 ms median and 10.04 ms p95. This did not measure Google API or Cloud Run latency. |

## ZIP handoff verification

The local integration preserves editable profiles and the existing Whitby directory. The updated Firestore emulator smoke test verifies profile creation, ownership, and the 200-character bio limit. The existing directory endpoint returned 98 venues in the format expected by the client.

## Follow-up feature verification

- A Flutter widget test posted a comment, relaunched the demo, and recovered the comment. It also switched to dark mode and confirmed the setting survived relaunch.
- Firestore emulator tests accepted valid restaurant submissions and comments, rejected invalid coordinates and forged authorship, and verified authenticated comment reads.
- A Chromium demo run created a restaurant, published a linked review, and found the restaurant and review again after reloading.
- The web release build and existing API tests passed with the follow-up changes.

## Production and device acceptance

These checks require a configured project or a native device.

1. Deploy the Firestore rules and Places service. Verify a production evaluator can sign in and another account sees a new review in real time.
2. Verify Google OAuth, Google Maps rendering, neighborhood geocoding, nearby ordering, opening hours, and directions with the project's production keys.
3. On each native platform, take a meal photo, save a restaurant, mark a visit, and verify reminder delivery. Relaunch after disabling the network and verify cached reviews and saved places.
4. Measure Places request latency and feed performance on the target network and hardware.

See the [README](../README.md) for reproduction commands and deployment configuration.
