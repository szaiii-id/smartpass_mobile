import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpass_mobile/app/core/theme/app_theme.dart';
import 'package:smartpass_mobile/app/data/models/api_results.dart';
import 'package:smartpass_mobile/app/modules/officer_scanner/scan_result_sheet.dart';

void main() {
  for (final (valid, used, title) in [
    (true, false, 'Tiket Valid!'),
    (false, true, 'Tiket Sudah Dipakai'),
    (false, false, 'Tiket Tidak Valid'),
  ]) {
    testWidgets('$title: petugas dapat kembali ke pemindai', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final result = ValidationResult(
        valid: valid,
        message: '',
        usedAt: used ? '19.05' : null,
        eventTitle: 'Festival Kuliner Banjar',
        buyerName: 'Pembeli Demo',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ScanResultSheet(result: result),
                ),
                child: const Text('Pindai'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pindai'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.text('Festival Kuliner Banjar'), findsOneWidget);
      final retry = find.text(valid ? 'Pindai Lagi' : 'Pindai Tiket Lain');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text(title), findsNothing);
    });
  }
}
