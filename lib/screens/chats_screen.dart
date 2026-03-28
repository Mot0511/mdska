import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../chat_store.dart';
import '../models/chat.dart';
import '../theme/telegram_ios_theme.dart';
import 'chat_room_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _showNewChatDialog(BuildContext context) async {
    final controller = TextEditingController();
    final created = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Новый чат'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            autofocus: true,
            placeholder: 'Название',
            maxLength: 80,
            padding: const EdgeInsets.all(12),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Создать'),
          ),
        ],
      ),
    );
    final name = controller.text;
    controller.dispose();
    if (!context.mounted || created != true) return;
    context.read<ChatStore>().createChat(name);
  }

  Future<void> _showNameDialog(BuildContext context, ChatStore store) async {
    final controller = TextEditingController(text: store.userDisplayName);
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Имя отправителя'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            autofocus: true,
            placeholder: 'Как вас подписать',
            maxLength: 32,
            padding: const EdgeInsets.all(12),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
    final text = controller.text;
    controller.dispose();
    if (!context.mounted || ok != true) return;
    store.setUserDisplayName(text);
  }

  String? _subtitle(Chat chat) {
    if (chat.messages.isEmpty) return null;
    final m = chat.messages.last;
    final preview = m.text.length > 36 ? '${m.text.substring(0, 36)}…' : m.text;
    return preview;
  }

  String _timeShort(Chat chat) {
    if (chat.messages.isEmpty) return '';
    final t = chat.messages.last.sentAt;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ChatStore>();
    store.ensureDefaultChat();
    final query = _search.text.trim().toLowerCase();
    var list = store.chats;
    if (query.isNotEmpty) {
      list = list.where((c) {
        final titleMatch = c.title.toLowerCase().contains(query);
        final sub = _subtitle(c)?.toLowerCase() ?? '';
        final subMatch = sub.contains(query);
        return titleMatch || subMatch;
      }).toList();
    }

    return Scaffold(
      backgroundColor: TelegramIosColors.listBackground,
      appBar: AppBar(
        leadingWidth: 72,
        leading: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              foregroundColor: TelegramIosColors.blue,
              padding: const EdgeInsets.only(left: 12),
            ),
            child: const Text(
              'Правка',
              style: TextStyle(
                fontFamily: '.SF Pro Text',
                fontSize: 17,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        title: const Text('Чаты'),
        actions: [
          IconButton(
            onPressed: () => _showNameDialog(context, store),
            icon: Icon(
              CupertinoIcons.person_crop_circle,
              color: TelegramIosColors.blue,
              size: 28,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              onPressed: () => _showNewChatDialog(context),
              icon: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: TelegramIosColors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 17),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: TelegramIosColors.searchFill,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.search,
                    size: 18,
                    color: TelegramIosColors.iconGray.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontFamily: '.SF Pro Text',
                        fontSize: 17,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Поиск',
                        hintStyle: TextStyle(
                          fontFamily: '.SF Pro Text',
                          color: TelegramIosColors.secondaryLabel,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ),
                  if (_search.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _search.clear();
                        setState(() {});
                      },
                      child: Icon(
                        CupertinoIcons.clear_circled_solid,
                        size: 18,
                        color: TelegramIosColors.iconGray.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Text(
                      query.isEmpty ? 'Нет чатов' : 'Ничего не найдено',
                      style: const TextStyle(
                        fontFamily: '.SF Pro Text',
                        color: TelegramIosColors.secondaryLabel,
                        fontSize: 17,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 0.5,
                      indent: 84,
                      endIndent: 0,
                      color: TelegramIosColors.separator,
                    ),
                    itemBuilder: (context, index) {
                      final chat = list[index];
                      final preview = _subtitle(chat);
                      final hint = preview ?? 'Нет сообщений';
                      final time = _timeShort(chat);
                      final letter = chat.title.isNotEmpty
                          ? chat.title.characters.first.toUpperCase()
                          : '?';
                      final avatarBg = telegramAvatarColor(chat.id);

                      return Material(
                        color: TelegramIosColors.listBackground,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChatRoomScreen(chatId: chat.id),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            child: SizedBox(
                              height: 60,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundColor: avatarBg,
                                    child: Text(
                                      letter,
                                      style: const TextStyle(
                                        fontFamily: '.SF Pro Text',
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          chat.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: '.SF Pro Text',
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.41,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          hint,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: '.SF Pro Text',
                                            fontSize: 15,
                                            color: TelegramIosColors.secondaryLabel,
                                            height: 1.15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (time.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      time,
                                      style: TextStyle(
                                        fontFamily: '.SF Pro Text',
                                        fontSize: 15,
                                        color: preview != null
                                            ? TelegramIosColors.secondaryLabel
                                            : TelegramIosColors.secondaryLabel.withValues(alpha: 0.5),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
