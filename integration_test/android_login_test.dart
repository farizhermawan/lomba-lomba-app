import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lomba_lomba/app.dart';
import 'package:lomba_lomba/services/api.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('login, buka acara dari Laravel, lalu logout', (tester) async {
    // Arrange
    const ticket = String.fromEnvironment('TEST_TICKET');
    if (ticket.isEmpty) {
      fail('Buat kode sekali pakai dengan php artisan demo:ticket.');
    }
    await tester.pumpWidget(const LombaApp());
    await tester.pumpAndSettle();
    if (find.text('Gunakan kode akses').evaluate().isEmpty) {
      fail('Keluar dari akun di emulator sebelum menjalankan tes.');
    }

    // Act
    await tester.tap(find.text('Gunakan kode akses'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ticket);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle(
      const Duration(milliseconds: 200),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 35),
    );

    // Assert
    expect(find.text('Acara saya'), findsOneWidget);
    expect(await MobileLogin.storage.containsKey(key: MobileLogin.key), isTrue);
    await tester.scrollUntilVisible(find.text('Pekan Olahraga'), 150);
    await tester.tap(find.text('Pekan Olahraga'));
    await tester.pumpAndSettle();
    expect(find.text('Balap Karung'), findsOneWidget);
    await tester.tap(find.byTooltip('Kode TV'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('10002'), findsNothing);
    expect(
      find.byType(SelectableText).evaluate().isNotEmpty ||
          find.text('Tambah TV').evaluate().isNotEmpty ||
          find.text('Izinkan').evaluate().isNotEmpty,
      isTrue,
    );
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(
      await MobileLogin.storage.containsKey(key: MobileLogin.key),
      isFalse,
    );
  });
}
