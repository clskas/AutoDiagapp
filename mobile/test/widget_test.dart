import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:auto_diag/screens/splash_screen.dart';

void main() {
  testWidgets('AutoDiag splash screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: SplashScreen(go: (_) {})));
    expect(find.text('AutoDiag'), findsWidgets);
  });
}
