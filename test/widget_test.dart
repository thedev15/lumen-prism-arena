import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumen_game/app/lumen_app.dart';
void main() {
  testWidgets('app boots to LUMEN home with Play', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LumenApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('LUMEN'), findsWidgets);
    expect(find.text('Play'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
