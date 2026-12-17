
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskmate/main.dart';
import 'package:taskmate/providers/task_provider.dart';

void main() {
  testWidgets('TaskMate berhasil ditampilkan', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TaskProvider(),
        child: const TaskMateApp(),
      ),
    );

    expect(find.text('TaskMate'), findsOneWidget);
  });
}
