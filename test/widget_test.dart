// Basic widget test for TodoApp

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_app/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoApp());

    // Verify the app title "Todo" appears in the AppBar
    expect(find.text('Todo'), findsOneWidget);

    // Verify the FAB with add icon exists
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });
}
