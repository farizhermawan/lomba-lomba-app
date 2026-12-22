import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/event_repository.dart';
import 'services/api.dart';

import 'package:flutter/foundation.dart';

import 'viewmodels/event_view_model.dart';

import 'theme/app_theme.dart';
import 'pages/events_page.dart';
import 'pages/login_page.dart';

class LombaApp extends StatefulWidget {
  const LombaApp({super.key, this.createRepository});

  final EventRepository Function()? createRepository;

  @override
  State<LombaApp> createState() => _LombaAppState();
}

class _LombaAppState extends State<LombaApp> {
  bool loading = false;
  String? message;
  bool get online => widget.createRepository == null;
  final navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    if (online) signIn(restore: true);
  }

  Future<void> signIn({bool restore = false, String? ticket}) async {
    if (loading) return;
    if (!online) {
      setState(() => session = EventViewModel(widget.createRepository!()));
      return;
    }
    setState(() {
      loading = true;
      message = null;
    });
    EventViewModel? pending;
    try {
      final token = restore
          ? await MobileLogin.storage.read(key: MobileLogin.key)
          : ticket == null
          ? await MobileLogin.google()
          : await MobileLogin.development(ticket);
      if (token == null || !mounted) return;
      final api = Api(token: token);
      pending = EventViewModel(
        EventRepository.empty(),
        api: api,
        onExpired: expire,
      );
      final error = await pending.refresh();
      if (error != null) throw ApiFailure(error);
      if (!restore) {
        await MobileLogin.storage.write(key: MobileLogin.key, value: token);
      }
      if (!mounted) return;
      session = pending;
      pending = null;
    } on ApiFailure catch (error) {
      message = error.message;
    } catch (_) {
      message = 'Belum berhasil masuk. Coba lagi.';
    } finally {
      pending?.dispose();
      if (mounted) setState(() => loading = false);
    }
  }

  void expire() {
    if (!mounted) return;
    navigator.currentState?.popUntil((route) => route.isFirst);
    signOut(expired: true);
  }

  EventViewModel? session;

  @override
  void dispose() {
    session?.dispose();
    super.dispose();
  }

  Future<void> signOut({bool expired = false}) async {
    final previous = session;
    setState(() {
      session = null;
      loading = online;
      message = null;
    });
    try {
      if (online) {
        await MobileLogin.storage.delete(key: MobileLogin.key);
        if (!expired) await previous?.api?.send('POST', 'auth/logout');
      }
    } catch (_) {
      message = 'Gagal menutup sesi di server. Periksa koneksi.';
    } finally {
      previous?.dispose();
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<EventViewModel?>.value(
        value: session,
        child: MaterialApp(
          navigatorKey: navigator,
          builder: (context, child) {
            final busy = context.watch<EventViewModel?>()?.busy ?? false;
            return Stack(
              children: [
                AbsorbPointer(absorbing: busy, child: child),
                if (busy) const SafeArea(child: LinearProgressIndicator()),
              ],
            );
          },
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
                  onSignIn: () => signIn(),
                  online: online,
                  loading: loading,
                  message: message,
                  onTicket: online && kDebugMode
                      ? (ticket) => signIn(ticket: ticket)
                      : null,
                ),
        ),
      );
}
