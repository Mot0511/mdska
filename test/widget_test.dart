import 'package:flutter_test/flutter_test.dart';
import 'package:messenger/chat_store.dart';
import 'package:messenger/main.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Показывает список чатов и чат «Общий»', (tester) async {
    final store = ChatStore()..ensureDefaultChat();
    await tester.pumpWidget(
      ChangeNotifierProvider<ChatStore>.value(
        value: store,
        child: const MessengerApp(),
      ),
    );

    expect(find.text('Чаты'), findsOneWidget);
    expect(find.text('Общий'), findsOneWidget);
  });
}
