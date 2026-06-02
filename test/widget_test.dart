import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/main.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    if (!sl.isRegistered<MoTvApp>()) {
      try {
        setupServiceLocator();
      } catch (_) {}
    }
  });

  testWidgets('App renders splash screen branding test', (WidgetTester tester) async {
    await tester.runAsync(() async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const MoTvApp());

      // Verify that the splash branding "Mo TV" renders.
      expect(find.text('Mo TV'), findsOneWidget);

      // Wait for delayed navigation timer to finish executing
      await Future.delayed(const Duration(seconds: 4));
    });
  });
}
