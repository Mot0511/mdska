import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Цвета и типографика в духе Telegram для iOS (светлая тема).
abstract final class TelegramIosColors {
  static const Color blue = Color(0xFF3390EC);
  static const Color bluePressed = Color(0xFF2B7FD6);
  static const Color navBar = Color(0xFFF7F7F7);
  static const Color listBackground = Color(0xFFFFFFFF);
  static const Color separator = Color(0xFFC6C6C8);
  static const Color secondaryLabel = Color(0xFF8E8E93);
  static const Color searchFill = Color(0xFFE9E9E9);
  static const Color chatBackground = Color(0xFFE8EDF2);
  static const Color incomingBubble = Color(0xFFFFFFFF);
  static const Color outgoingBubble = Color(0xFF3390EC);
  static const Color outgoingText = Color(0xFFFFFFFF);
  static const Color incomingText = Color(0xFF000000);
  static const Color timeOutgoing = Color(0x99FFFFFF);
  static const Color timeIncoming = Color(0xFF8D8E93);
  static const Color inputBar = Color(0xFFF7F7F7);
  static const Color inputFieldFill = Color(0xFFFFFFFF);
  static const Color iconGray = Color(0xFF8E8E93);
}

ThemeData buildTelegramIosTheme() {
  const platform = TargetPlatform.iOS;
  return ThemeData(
    useMaterial3: true,
    platform: platform,
    brightness: Brightness.light,
    scaffoldBackgroundColor: TelegramIosColors.listBackground,
    primaryColor: TelegramIosColors.blue,
    colorScheme: ColorScheme.light(
      primary: TelegramIosColors.blue,
      onPrimary: Colors.white,
      surface: TelegramIosColors.listBackground,
      onSurface: Colors.black,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      backgroundColor: TelegramIosColors.navBar,
      surfaceTintColor: Colors.transparent,
      foregroundColor: TelegramIosColors.blue,
      titleTextStyle: TextStyle(
        fontFamily: '.SF Pro Text',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: TelegramIosColors.secondaryLabel,
      textColor: Colors.black,
    ),
    dividerTheme: const DividerThemeData(
      color: TelegramIosColors.separator,
      thickness: 0.5,
      space: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFFF2F2F7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      },
    ),
    cupertinoOverrideTheme: const CupertinoThemeData(
      primaryColor: TelegramIosColors.blue,
      brightness: Brightness.light,
      scaffoldBackgroundColor: TelegramIosColors.listBackground,
      barBackgroundColor: Color(0xF0F9F9F9),
      textTheme: CupertinoTextThemeData(
        primaryColor: TelegramIosColors.blue,
      ),
    ),
  );
}

Color telegramAvatarColor(String seed) {
  const palette = <int>[
    0xFF3390EC,
    0xFF6ABE3F,
    0xFFE53935,
    0xFFFB8C00,
    0xFF8E44AD,
    0xFF00ACC1,
    0xFFD4A017,
    0xFF5C6BC0,
  ];
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return Color(palette[h % palette.length]);
}
