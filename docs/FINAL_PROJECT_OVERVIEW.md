# BiteFeed final project overview

BiteFeed provides a short-form dining timeline, a restaurant map, and a profile for personal reviews and saved items. It can operate against a Firebase project or as a local demo with sample data. The demo supports review creation, ratings, dates, photos, likes, bookmarks, follows, comments, and restaurant-linked reviews. Diners can also add venues by placing a pin at the map center. The profile includes a persistent light and dark mode setting.

| Component | Responsibility |
| --- | --- |
| Flutter views and go_router | Sign-in, feed, discovery, profile, venue details, and review composer |
| PostService and LocalStore | Session state, live review and profile streams, mutations, and on-device persistence |
| Firebase Authentication | Email/password and Google sign-in, session identity, and evaluator account provisioning |
| Firestore | Reviews, comments, community venues, per-user likes, private profile data, and authorization rules |
| Cloud Run Places service | Firebase token verification, Google Places queries, restaurant details, and geocoding |
| Native device integrations | Camera/gallery, location, SQLite, and local visit reminders |

## Delivery timeline

- **November 9 milestone** covered navigation, the feed and profile skeleton, and notification scaffolding.
- **November 24 baseline** configured Firebase and Firestore on the main branch.
- **December 2 integration** incorporated the team's review-composer branch and connected the main application flows and service configuration. Git history retains the underlying contributor record.
- **December 3 follow-up** added the remaining comment and community venue workflows, foreground feed notices, and dark mode.
- **Final deployment** requires the team's Firebase project, Google Maps keys, Cloud Run service identity, and evaluator credentials. The README describes the deployment and account provisioning.

## Future work and open decisions

The mobile app caches data in an embedded SQLite database. Firebase is the shared database, and the Cloud Run service is stateless. Redis and a hosted SQLite instance were left out of this implementation. The timeline is capped at 50 recent reviews. Paginated history and dedicated saved-review retrieval would extend that window.

The team needs to choose a source license, confirm the evaluator login details and sharing channel, and confirm the target Firebase, Google Cloud, and Docker registry accounts. The reminder uses an explicit visit confirmation from a saved venue. Background visit detection would require a separate product and permissions decision. Feed notices appear while the app receives live updates. Background push delivery is outside this implementation.
