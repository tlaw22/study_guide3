import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide3/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('places read-aloud service in chapters menu', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const Mod4StudyGuideApp());
    await tester.pumpAndSettle();

    expect(find.text('Download All Notes (.txt)'), findsOneWidget);
    expect(find.text('Free Read Aloud Service'), findsNothing);

    await tester.tap(find.byTooltip('Table of Contents'));
    await tester.pumpAndSettle();

    expect(find.text('Free Read Aloud Service'), findsOneWidget);
  });
}
