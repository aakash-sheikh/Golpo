import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:golpo/firebase_options.dart';

import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/state_management/message_provider.dart';
import 'package:golpo/state_management/settings_provider.dart';
import 'package:golpo/state_management/room_provider.dart';

import 'package:golpo/screens/auth_gate.dart';

import 'package:golpo/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print("🔥 GOLPO DEBUG TEST");

  debugPrint('====================================');
  debugPrint('GOLPO STARTING...');
  debugPrint('====================================');

  try {
    // 1. Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('Firebase initialized successfully');

    // 2. Initialize Firebase Cloud Messaging
    await NotificationService.initialize();

    debugPrint('Notification service initialized successfully');
  } catch (e, stackTrace) {
    debugPrint('====================================');
    debugPrint('STARTUP ERROR');
    debugPrint('$e');
    debugPrint(stackTrace.toString());
    debugPrint('====================================');
  }

  // 3. Start Flutter application
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Authentication
        ChangeNotifierProvider(
          create: (context) => AuthProvider(),
        ),

        // Users
        ChangeNotifierProvider(
          create: (context) => UserProvider(),
        ),

        // Chat rooms
        ChangeNotifierProvider(
          create: (context) => ChatProvider(),
        ),

        // Messages
        ChangeNotifierProxyProvider<ChatProvider, MessageProvider>(
          create: (context) => MessageProvider(
            chatProvider: Provider.of<ChatProvider>(
              context,
              listen: false,
            ),
          ),
          update: (
            context,
            chatProvider,
            previousMessageProvider,
          ) {
            return MessageProvider(
              chatProvider: chatProvider,
            );
          },
        ),

        // Settings
        ChangeNotifierProvider(
          create: (context) => SettingsProvider()..loadSettings(),
        ),

        // Custom Rooms (bonus feature)
        ChangeNotifierProvider(
          create: (context) => RoomProvider(),
        ),
      ],

      child: const AppView(),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return MaterialApp(
      title: 'GOLPO',

      debugShowCheckedModeBanner: false,

      // LIGHT THEME
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      // DARK THEME
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      // GLOBAL DARK MODE
      themeMode: settings.darkModeEnabled
          ? ThemeMode.dark
          : ThemeMode.light,

      // AUTH GATE
      home: const AuthGate(),
    );
  }
}