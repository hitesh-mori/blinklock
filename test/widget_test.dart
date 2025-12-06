import 'package:flutter_test/flutter_test.dart';
import 'package:blinklock/main.dart';
import 'package:blinklock/services/settings_service.dart';
import 'package:blinklock/services/storage_service.dart';
import 'package:blinklock/services/eye_guard_controller.dart';

void main() {
  testWidgets('BlinkLock app smoke test', (WidgetTester tester) async {
    final settingsService = SettingsService();
    final storageService = StorageService();
    final eyeGuardController = EyeGuardController();

    await tester.pumpWidget(
      BlinkLockApp(
        settingsService: settingsService,
        storageService: storageService,
        eyeGuardController: eyeGuardController,
      ),
    );

    // Verify the app renders
    expect(find.text('BlinkLock'), findsAny);
  });
}
