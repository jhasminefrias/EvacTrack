import 'package:evac_track/app.dart';
import 'package:evac_track/screens/assistance_screen.dart';
import 'package:evac_track/screens/evacuee_directory_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Demo login opens dashboard, directory, profile, and registration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const EvacTrackApp(demoMode: true));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Welcome to EvaTrack!'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your username'),
      'admin',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your password'),
      'admin123',
    );
    final loginBtn = find.widgetWithText(FilledButton, 'Log in');
    await tester.ensureVisible(loginBtn);
    await tester.pumpAndSettle();
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    expect(find.text('Operations overview'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Lilingayon Central School'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Valencia City Gymnasium'), findsWidgets);
    expect(find.text('Bagontaas Covered Court'), findsWidgets);
    expect(find.text('Lilingayon Central School'), findsWidgets);

    // Switch to Evacuees Directory tab
    await tester.tap(find.text('Evacuees'));
    await tester.pumpAndSettle();

    expect(find.text('Evacuee directory'), findsOneWidget);

    final directoryScroll = find.descendant(
      of: find.byType(EvacueeDirectoryScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Maria Santos'),
      200,
      scrollable: directoryScroll.first,
    );
    await tester.pumpAndSettle();

    expect(find.text('4 records'), findsOneWidget);
    await tester.tap(find.text('Maria Santos'));
    await tester.pumpAndSettle();

    expect(find.text('Current stay'), findsOneWidget);
    expect(find.text('Edit record'), findsOneWidget);

    await tester.tap(find.text('Back to directory'));
    await tester.pumpAndSettle();

    // Switch to Registration tab
    await tester.tap(find.text('Registration'));
    await tester.pumpAndSettle();

    expect(find.text('Register an evacuee'), findsOneWidget);
    expect(find.text('Personal information'), findsOneWidget);

    // Switch to Map tab
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();

    expect(find.text('Center map'), findsOneWidget);
    expect(find.text('3 operating centers'), findsOneWidget);

    // Switch to Transfers tab
    await tester.tap(find.text('Transfers'));
    await tester.pumpAndSettle();

    expect(find.text('Transfer history'), findsOneWidget);
    expect(find.text('Record transfer'), findsOneWidget);

    // Switch to Assistance tab
    await tester.tap(find.text('Assistance'));
    await tester.pumpAndSettle();

    expect(find.text('Record assistance'), findsOneWidget);
    final assistScroll = find.descendant(
      of: find.byType(AssistanceScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Assistance records'),
      200,
      scrollable: assistScroll.first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Assistance records'), findsOneWidget);
  });
}
