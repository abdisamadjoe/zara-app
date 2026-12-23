// PLACEHOLDER. Replace by running, from the project root:
//
//   flutterfire configure --project=<your-firebase-project-id> --platforms=android,ios
//
// That command overwrites this file with the real keys and adds
// android/app/google-services.json and ios/Runner/GoogleService-Info.plist.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase is not configured yet. Run `flutterfire configure` (see README.md).');
}
