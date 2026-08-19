import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:golpo/firebase_options.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/state_management/message_provider.dart';
import 'package:golpo/screens/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => ChatProvider(),
        ),
        ChangeNotifierProxyProvider<ChatProvider, MessageProvider>(
          create: (context) => MessageProvider(
            chatProvider: Provider.of<ChatProvider>(context, listen: false),
          ),
          update: (context, chatProvider, previousMessageProvider) =>
              MessageProvider(chatProvider: chatProvider),
        ),
      ],
      child: MaterialApp(
        title: 'GOLPO',
        debugShowCheckedModeBanner: false,

        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
          ),
          useMaterial3: true,
        ),

        // App starts on AuthGate, which restores a saved session
        // and routes to Home if logged in, or Register if not.
        home: const AuthGate(),
      ),
    );
  }
}