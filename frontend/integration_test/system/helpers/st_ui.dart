import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'st_config.dart';

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 650; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for UI: $finder');
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  if (StConfig.demo) await tester.pump(const Duration(seconds: 2));
}

Future<void> fillField(WidgetTester tester, int index, String value) async {
  final field = find.byType(TextFormField).at(index);
  await waitFor(tester, field);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}
