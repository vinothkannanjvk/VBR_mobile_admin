import 'package:flutter_test/flutter_test.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/main.dart';

void main() {
  testWidgets('VBR App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame starting at splash (Mobile)
    await tester.pumpWidget(const VbrApp(isWebOverride: false, initialRoute: AppPages.INITIAL));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify splash screen elements exist
    expect(find.text('VBR'), findsOneWidget);
    expect(find.text('3D & 4D Prediction Analyst'), findsOneWidget);

    // Wait for auto timer transition to Welcome Screen
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Verify Welcome screen elements exist
    expect(find.text('Welcome to my\nfamily members'), findsOneWidget);
    expect(find.text("LET'S GO! >>"), findsOneWidget);
  });
}
