import 'package:flutter/material.dart';

import '../models/message.dart';
import '../theme/telegram_ios_theme.dart';

class TelegramMessageBubble extends StatelessWidget {
  const TelegramMessageBubble({
    super.key,
    required this.message,
    required this.showAuthor,
    required this.formatTime,
  });

  final Message message;
  final bool showAuthor;
  final String Function(DateTime t) formatTime;

  @override
  Widget build(BuildContext context) {
    final outgoing = message.isOutgoing;
    final bubbleColor =
        outgoing ? TelegramIosColors.outgoingBubble : TelegramIosColors.incomingBubble;
    final textColor = outgoing ? TelegramIosColors.outgoingText : TelegramIosColors.incomingText;
    final timeColor = outgoing ? TelegramIosColors.timeOutgoing : TelegramIosColors.timeIncoming;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(outgoing ? 18 : 5),
      bottomRight: Radius.circular(outgoing ? 5 : 18),
    );

    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.76,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 7, 11, 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showAuthor && !outgoing) ...[
              Text(
                message.author,
                style: const TextStyle(
                  fontFamily: '.SF Pro Text',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: TelegramIosColors.blue,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    message.text,
                    style: TextStyle(
                      fontFamily: '.SF Pro Text',
                      fontSize: 17,
                      height: 1.25,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Padding(
                  padding: const EdgeInsets.only(bottom: 1),
                  child: Text(
                    formatTime(message.sentAt),
                    style: TextStyle(
                      fontFamily: '.SF Pro Text',
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w400,
                      color: timeColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          left: outgoing ? 48 : 0,
          right: outgoing ? 0 : 48,
          bottom: 2,
        ),
        child: bubble,
      ),
    );
  }
}
