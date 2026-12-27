import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:consistency/main.dart';

void main() {
  testWidgets('app builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ConsistencyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
