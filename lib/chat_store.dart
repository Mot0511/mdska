import 'dart:math';

import 'package:flutter/foundation.dart';

import 'models/chat.dart';
import 'models/message.dart';

class ChatStore extends ChangeNotifier {
  ChatStore() : _random = Random();

  final Random _random;
  final List<Chat> _chats = [];

  String _userDisplayName = 'Я';

  String get userDisplayName => _userDisplayName;

  /// Имя отправителя (как в Telegram отображается у получателя в группе).
  void setUserDisplayName(String name) {
    final t = name.trim();
    _userDisplayName = t.isEmpty
        ? 'Я'
        : (t.length > 32 ? t.substring(0, 32) : t);
    notifyListeners();
  }

  List<Chat> get chats => List.unmodifiable(_chats);

  Chat? chatById(String id) {
    try {
      return _chats.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  void ensureDefaultChat() {
    if (_chats.isEmpty) {
      final chat = Chat(id: _makeId(), title: 'Общий');
      chat.messages.add(
        Message(
          id: _makeId(),
          text: 'Добро пожаловать. Создайте чат кнопкой с карандашом.',
          author: 'Подсказка',
          sentAt: DateTime.now(),
          isOutgoing: false,
        ),
      );
      _chats.add(chat);
      notifyListeners();
    }
  }

  Chat createChat(String title) {
    final trimmed = title.trim();
    final name = trimmed.isEmpty ? 'Новый чат' : trimmed;
    final chat = Chat(id: _makeId(), title: name.length > 80 ? name.substring(0, 80) : name);
    _chats.add(chat);
    notifyListeners();
    return chat;
  }

  void sendMessage(String chatId, String text) {
    final chat = chatById(chatId);
    if (chat == null) return;
    final t = text.trim();
    if (t.isEmpty) return;
    final author = _userDisplayName;
    chat.messages.add(
      Message(
        id: _makeId(),
        text: t.length > 2000 ? t.substring(0, 2000) : t,
        author: author,
        sentAt: DateTime.now(),
        isOutgoing: true,
      ),
    );
    notifyListeners();
  }

  String _makeId() => '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(0x7fffffff)}';
}
