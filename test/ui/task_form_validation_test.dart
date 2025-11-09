import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/ui/screens/task_editor.dart';

void main() {
  testWidgets('Form should show error when title empty', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: TaskEditor(listId: 'L1')),
      ),
    );

    await tester.tap(find.text('Create Task'));
    await tester.pump();

    expect(find.text('Title required'), findsOneWidget);
  });
}
