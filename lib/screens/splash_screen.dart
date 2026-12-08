import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../widgets/auth_backdrop.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackdrop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/evatrack_logo.png',
                  width: 240,
                  height: 226,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                Text(
                  'EvaTrack',
                  style: GoogleFonts.poppins(
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tracking People, Supporting Safety.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.authMuted,
                  ),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
