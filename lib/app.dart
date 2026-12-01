import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/event_repository.dart';
import 'viewmodels/event_view_model.dart';

import 'theme/app_theme.dart';
import 'pages/events_page.dart';
import 'pages/login_page.dart';

class LombaApp extends StatefulWidget {
  const LombaApp({super.key});

  @override
  State<LombaApp> createState() => _LombaAppState();
}

class _LombaAppState extends State<LombaApp> {
  // Repository baru dibuat setiap kali panitia memulai sesi demo.
  EventViewModel? session;

  @override
  void dispose() {
    session?.dispose();
    super.dispose();
  }

  void signOut() {
    final previous = session;
    setState(() => session = null);
    previous?.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<EventViewModel?>.value(
        value: session,
        child: MaterialApp(
          title: 'Lomba-Lomba',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: teal),
            scaffoldBackgroundColor: const Color(0xFFF4F8F8),
            appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF4F8F8)),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          home: session != null
              ? EventsPage(onLogout: signOut)
              : LoginPage(
                  onSignIn: () => setState(() {
                    session = EventViewModel(EventRepository());
                  }),
                ),
        ),
      );
}
