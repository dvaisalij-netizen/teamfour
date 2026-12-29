# Firebase Cloud Sync Setup (Optional)

EvacuationFlow works **100% offline-first** out of the box using local persistence (`shared_preferences`). No fake credentials are embedded.

To enable live Firebase Authentication and Cloud Firestore sync:

1. Create a project in the Firebase Console.
2. Enable **Authentication → Email/Password** and **Cloud Firestore**.
3. Register an Android app with package name: `com.example.evacuation_flow`.
4. Download the real `google-services.json` and place it at:
   `Source-Code/android/app/google-services.json`
5. Add the Firebase dependencies in `Source-Code/pubspec.yaml`:
   ```yaml
   firebase_core: ^latest
   firebase_auth: ^latest
   cloud_firestore: ^latest
   ```
6. Run `flutterfire configure` from `Source-Code/`.
7. Update `Source-Code/lib/services/firebase_sync_service.dart` to connect real Auth and Firestore collections (`users/{uid}/buildings`, `users/{uid}/plans`).
8. Configure Firestore Security Rules so each user can only read/write their own records.
