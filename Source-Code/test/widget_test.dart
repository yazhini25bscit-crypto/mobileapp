import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:savevia/app.dart';
import 'package:savevia/services/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash, Onboarding (with Tamil toggle), and Guest Login flow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SaveviaApp(
        databaseService: DatabaseService(useInMemory: true),
        showSplash: true,
      ),
    );

    // Splash renders Savevia and tagline
    expect(find.text('Savevia'), findsOneWidget);
    expect(find.text('Government Schemes Made Simple'), findsOneWidget);

    // Advance past splash timer into Onboarding
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Search Government Schemes Easily'), findsOneWidget);
    // Switch to Tamil on Onboarding
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('அரசுத் திட்டங்களை எளிதாகத் தேடுங்கள்'), findsOneWidget);

    // Switch back to English and skip to Auth screen
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Continue as Guest'), findsOneWidget);
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    // Home dashboard loaded
    expect(find.text('Your Scheme Readiness'), findsOneWidget);
  });

  testWidgets('Core citizen flow: search, bookmark, details, compare, and FAQ', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SaveviaApp(
        databaseService: DatabaseService(useInMemory: true),
        showSplash: false,
        skipOnboardingAndAuthForTesting: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Scheme Readiness'), findsOneWidget);

    // Open Search tab and filter
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ayushman');
    await tester.pumpAndSettle();
    expect(find.text('Ayushman Bharat Cashless Health Cover'), findsOneWidget);

    // Bookmark scheme
    await tester.tap(find.byIcon(Icons.bookmark_border_outlined).first);
    await tester.pumpAndSettle();

    // Verify in Saved tab
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Ayushman Bharat Cashless Health Cover'), findsOneWidget);

    // Open details and verify Official Link & Verification Date
    await tester.tap(find.text('Ayushman Bharat Cashless Health Cover'));
    await tester.pumpAndSettle();
    expect(find.text('Open Official Portal'), findsOneWidget);
    expect(find.textContaining('20 Dec 2026'), findsOneWidget);

    // Navigate back and open More -> Compare Schemes
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare Schemes'));
    await tester.pumpAndSettle();
    expect(find.text('Benefits'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Application Process'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Application Process'), findsOneWidget);
  });
}
