import 'package:flutter_test/flutter_test.dart';
import 'package:sixteen_dolar/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyStyleApp());

    // Verify that Splash Screen displays logo title and tagline.
    expect(find.text('MyStyle'), findsOneWidget);
    expect(find.text('Your wardrobe, organized.'), findsOneWidget);

    // Pump to let the 3-second splash timer fire and settle
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
