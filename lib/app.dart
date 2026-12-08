import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';

class EvacTrackApp extends StatelessWidget {
  const EvacTrackApp({super.key, this.demoMode = false});

  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(demoMode: demoMode),
          dispose: (_, service) => service.dispose(),
        ),
        Provider<FirestoreService>(
          create: (_) => FirestoreService(demoMode: demoMode),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (ctx) => AuthProvider(ctx.read<AuthService>()),
        ),
      ],
      child: MaterialApp(
        title: 'EvacTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}

/// Shows splash while loading, login when signed out / not approved,
/// and the main app only for approved (active) users.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.initializing) return const SplashScreen();
    if (auth.isAuthorized) return const MainShell();
    return const LoginScreen();
  }
}
