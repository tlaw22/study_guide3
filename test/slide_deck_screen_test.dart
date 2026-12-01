import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide3/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('TTS settings button appears on desktop', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const Mod4StudyGuideApp());
    await tester.pumpAndSettle();

    expect(find.text('Download All Notes (.txt)'), findsOneWidget);
  });
}
