import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:golpo/firebase_options.dart';

// Providers
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/state_management/message_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/settings_provider.dart';

// Screens
import 'package:golpo/screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const GolpoApp());
}

class GolpoApp extends StatelessWidget {
  const GolpoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ========================================================
        // AUTH PROVIDER
        // ========================================================

        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),

        // ========================================================
        // CHAT PROVIDER
        // ========================================================

        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(),
        ),

        // ========================================================
        // USER PROVIDER
        // ========================================================

        ChangeNotifierProvider<UserProvider>(
          create: (_) => UserProvider(),
        ),

        // ========================================================
        // MESSAGE PROVIDER
        // ========================================================

        ChangeNotifierProvider<MessageProvider>(
          create: (context) => MessageProvider(
            chatProvider: Provider.of<ChatProvider>(
              context,
              listen: false,
            ),
          ),
        ),

        // ========================================================
        // SETTINGS PROVIDER
        // ========================================================

        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider()..loadSettings(),
        ),
      ],

      // ==========================================================
      // APP
      // ==========================================================

      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'Golpo',

        theme: ThemeData(
          useMaterial3: true,

          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF5677),
          ),

          scaffoldBackgroundColor: Colors.white,
        ),

        home: const AuthGate(),
      ),
    );
  }
}