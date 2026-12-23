import 'dart:io';

import 'package:flutter_camera_app/app.dart';
import 'package:flutter_camera_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots gracefully with no camera and shows all three tabs', (
    tester,
  ) async {
    final tempDir = Directory.systemTemp.createTempSync('lensbd_widget_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    // Bootstrap does real file IO, so mount inside runAsync and give it
    // real time to finish. There is no camera plugin in tests, so the
    // no-camera state must appear.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        LensBDApp(storageService: StorageService(documentsDir: tempDir)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Camera'), findsWidgets);
    expect(find.text('Gallery'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('No camera available'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Gallery tab: empty state + stats.
    await tester.tap(find.text('Gallery').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No captures yet'), findsOneWidget);
    expect(find.text('Open camera'), findsOneWidget);

    // Settings tab: theme choices + about section.
    await tester.tap(find.text('Settings').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Rule-of-thirds grid'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Md Rabbi Rayhan'),
      200,
    );
    expect(find.textContaining('Md Rabbi Rayhan'), findsWidgets);
  });
}
