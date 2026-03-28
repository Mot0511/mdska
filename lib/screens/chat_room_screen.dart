import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../chat_store.dart';
import '../models/message.dart';
import '../theme/telegram_ios_theme.dart';
import '../widgets/telegram_message_bubble.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId});

  final String chatId;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final store = context.read<ChatStore>();
    store.sendMessage(widget.chatId, _messageController.text);
    _messageController.clear();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool _showAuthor(Message msg, int index, List<Message> list) {
    if (msg.isOutgoing) return false;
    if (index == 0) return true;
    return list[index - 1].author != msg.author;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ChatStore>();
    final chat = store.chatById(widget.chatId);

    if (chat == null) {
      return Scaffold(
        backgroundColor: TelegramIosColors.navBar,
        appBar: AppBar(title: const Text('Чат')),
        body: const Center(child: Text('Чат не найден')),
      );
    }

    final messages = List<Message>.from(chat.messages);

    return Scaffold(
      backgroundColor: TelegramIosColors.chatBackground,
      appBar: AppBar(
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).maybePop(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.back,
                color: TelegramIosColors.blue,
                size: 34,
              ),
              Text(
                'Чаты',
                style: TextStyle(
                  fontFamily: '.SF Pro Text',
                  fontSize: 17,
                  color: TelegramIosColors.blue,
                ),
              ),
            ],
          ),
        ),
        leadingWidth: 96,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              chat.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: '.SF Pro Text',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            Text(
              'был(а) недавно',
              style: TextStyle(
                fontFamily: '.SF Pro Text',
                fontSize: 13,
                color: TelegramIosColors.secondaryLabel.withValues(alpha: 0.95),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      'Нет сообщений',
                      style: TextStyle(
                        fontFamily: '.SF Pro Text',
                        fontSize: 17,
                        color: TelegramIosColors.secondaryLabel.withValues(alpha: 0.8),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: TelegramMessageBubble(
                          message: msg,
                          showAuthor: _showAuthor(msg, index, messages),
                          formatTime: _formatTime,
                        ),
                      );
                    },
                  ),
          ),
          _TelegramInputBar(
            controller: _messageController,
            onSend: _send,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }
}

class _TelegramInputBar extends StatelessWidget {
  const _TelegramInputBar({
    required this.controller,
    required this.onSend,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: TelegramIosColors.inputBar,
        border: Border(
          top: BorderSide(color: Color(0xFFDCDCDC), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () {},
                icon: Icon(
                  CupertinoIcons.paperclip,
                  color: TelegramIosColors.iconGray,
                  size: 26,
                ),
              ),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40, maxHeight: 120),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: TelegramIosColors.inputFieldFill,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    maxLines: null,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(
                      fontFamily: '.SF Pro Text',
                      fontSize: 17,
                      height: 1.25,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Сообщение',
                      hintStyle: TextStyle(
                        fontFamily: '.SF Pro Text',
                        color: TelegramIosColors.secondaryLabel,
                        fontSize: 17,
                      ),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                    onSubmitted: (_) {
                      if (controller.text.trim().isNotEmpty) onSend();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 4),
              if (hasText)
                Material(
                  color: TelegramIosColors.blue,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onSend,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                )
              else
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    CupertinoIcons.mic_fill,
                    color: TelegramIosColors.iconGray,
                    size: 28,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
