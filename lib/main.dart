import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'chat_store.dart';
import 'screens/chats_screen.dart';
import 'theme/telegram_ios_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://hposvxpbdcgzrthylvky.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhwb3N2eHBiZGNnenJ0aHlsdmt5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ2OTUwNzUsImV4cCI6MjA5MDI3MTA3NX0.7xeoRLk6XwPXuWCpSZdwe0Y0kNMwIGkVTgu84JyHElQ',
  );

  final store = ChatStore()..ensureDefaultChat();
  runApp(
    ChangeNotifierProvider<ChatStore>.value(
      value: store,
      child: const MessengerApp(),
    ),
  );
}

class MessengerApp extends StatelessWidget {
  const MessengerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telegram',
      debugShowCheckedModeBanner: false,
      theme: buildTelegramIosTheme(),
      home: const ChatsScreen(),
    );
  }
}
