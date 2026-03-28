import 'message.dart';

class Chat {
  Chat({
    required this.id,
    required this.title,
    List<Message>? messages,
  }) : messages = messages ?? [];

  final String id;
  String title;
  final List<Message> messages;
}
