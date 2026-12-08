import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_options.dart';

bool _hasConfiguredFirebase() {
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    return !options.apiKey.startsWith('REPLACE_');
  } catch (_) {
    return false;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final useFirebase = _hasConfiguredFirebase();
  if (useFirebase) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  runApp(EvacTrackApp(demoMode: !useFirebase));
}
