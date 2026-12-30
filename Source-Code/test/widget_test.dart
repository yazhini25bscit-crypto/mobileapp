import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:savevia/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Savevia user flow: explore, bookmark, search, and checklist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SaveviaApp());
    await tester.pumpAndSettle();

    // Guide tab displays Savevia header and readiness card
    expect(find.text('Scheme Bookmark Guide'), findsOneWidget);
    expect(find.text('Your Scheme Readiness'), findsOneWidget);

    // Bookmark the first scheme card visible in Search tab
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Search Schemes'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Ayushman');
    await tester.pumpAndSettle();
    expect(find.text('Ayushman Bharat Cashless Health Cover'), findsOneWidget);

    // Tap bookmark icon on the filtered scheme card
    await tester.tap(find.byIcon(Icons.bookmark_border_outlined).first);
    await tester.pumpAndSettle();

    // Switch to Bookmarks tab and verify scheme is listed
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Ayushman Bharat Cashless Health Cover'), findsOneWidget);

    // Open scheme details and switch to Examples and Next Steps tabs
    await tester.tap(find.text('Ayushman Bharat Cashless Health Cover'));
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Examples'), findsOneWidget);

    await tester.tap(find.text('Examples'));
    await tester.pumpAndSettle();
    expect(find.text('Clear Real-Life Examples'), findsOneWidget);

    await tester.tap(find.text('Next Steps'));
    await tester.pumpAndSettle();
    expect(find.text('Actionable Next Steps'), findsOneWidget);
  });
}
