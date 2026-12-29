/// Firebase Cloud Sync Adapter.
///
/// EvacuationFlow runs completely offline-first out of the box.
/// Live Firebase Authentication and Cloud Firestore sync activate only when a
/// real `android/app/google-services.json` (and matching `firebase_options.dart`)
/// is configured by the project owner. No fake credentials are embedded.
class FirebaseSyncService {
  const FirebaseSyncService();

  bool get isConfigured => false;

  String get statusLabel => isConfigured
      ? 'Connected to Firebase'
      : 'Offline-first mode (Firebase config not attached)';

  List<String> get setupSteps => const [
        '1. Create a Firebase project and enable Email/Password Auth + Cloud Firestore.',
        '2. Register Android package com.example.evacuation_flow.',
        '3. Place the real google-services.json inside Source-Code/android/app/.',
        '4. Add firebase_core, firebase_auth, and cloud_firestore to pubspec.yaml.',
        '5. Run flutterfire configure and replace the stub methods in FirebaseSyncService.',
      ];

  Future<bool> syncNow() async {
    if (!isConfigured) return false;
    return true;
  }
}
