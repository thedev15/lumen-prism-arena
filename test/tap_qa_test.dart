import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumen_game/app/lumen_app.dart';
void main(){ testWidgets('tap play opens game',(t)async{
 t.view.physicalSize=const Size(390,844); t.view.devicePixelRatio=1; addTearDown(t.view.reset);
 await t.pumpWidget(const LumenApp());
 await t.pump(const Duration(seconds:3));
 await t.tap(find.text('Play'));
 await t.pump(); await t.pump(const Duration(milliseconds:600)); await t.pump(const Duration(seconds:2));
 expect(find.byIcon(Icons.pause_rounded), findsWidgets);
});}
