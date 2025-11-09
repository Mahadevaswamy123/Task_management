import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:task_management/ui/screens/lists_screen.dart';

void main() {
  testGoldens('Lists Screen UI Snapshot', (tester) async {
    await tester.pumpWidgetBuilder(const ProviderScope(child: ListsScreen()));

    await screenMatchesGolden(tester, 'lists_screen');
  });
}
