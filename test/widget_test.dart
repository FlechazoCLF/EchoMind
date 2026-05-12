import 'package:echomind/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EchoMind renders the home screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('EchoMind 用户'), findsOneWidget);
    expect(find.text('今日待复习'), findsOneWidget);
    expect(find.text('添加记忆'), findsOneWidget);
  });
}
