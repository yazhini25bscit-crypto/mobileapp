import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/app.dart';

void main() {
  testWidgets('SaveviaApp renders base navigation shell', (WidgetTester tester) async {
    await tester.pumpWidget(const SaveviaApp());

    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.text('Checklist'), findsOneWidget);
  });
}
