import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'controllers/task_controller.dart';
import 'screens/home_page.dart';
import 'screens/task_detail_page.dart';
import 'services/notification_service.dart';

class GorevTakipApp extends StatefulWidget {
  const GorevTakipApp({
    super.key,
    required this.controller,
    required this.notifications,
  });

  final TaskController controller;
  final NotificationService notifications;

  @override
  State<GorevTakipApp> createState() => _GorevTakipAppState();
}

class _GorevTakipAppState extends State<GorevTakipApp> {
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    widget.notifications.selectedTaskId.addListener(_openNotificationTask);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openNotificationTask(),
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    widget.notifications.selectedTaskId.removeListener(_openNotificationTask);
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _openNotificationTask() {
    final taskId = widget.notifications.selectedTaskId.value;
    if (taskId == null || widget.controller.taskById(taskId) == null) return;
    widget.notifications.selectedTaskId.value = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) =>
              TaskDetailPage(controller: widget.controller, taskId: taskId),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'GörevTakip',
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: widget.controller.isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HomePage(controller: widget.controller),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF264653),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF4F6F5)
          : const Color(0xFF101515),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFFF4F6F5)
            : const Color(0xFF101515),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
