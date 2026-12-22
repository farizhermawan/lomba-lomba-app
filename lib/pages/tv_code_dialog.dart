import 'dart:async';

import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/api.dart';

class TvCodeDialog extends StatefulWidget {
  const TvCodeDialog({
    super.key,
    required this.event,
    required this.api,
    this.onExpired,
  });

  final Event event;
  final Api? api;
  final VoidCallback? onExpired;

  @override
  State<TvCodeDialog> createState() => _TvCodeDialogState();
}

class _TvCodeDialogState extends State<TvCodeDialog> {
  Timer? timer;
  Timer? countdown;
  String? pairId, code, confirmation, error;
  String status = 'loading';
  bool busy = false;
  int seconds = 0;
  List<Map<String, dynamic>> screens = [];

  @override
  void initState() {
    super.initState();
    request('open');
  }

  @override
  void dispose() {
    timer?.cancel();
    countdown?.cancel();
    super.dispose();
  }

  void expireInvitation() {
    countdown?.cancel();
    seconds = 0;
    status = 'closed';
    code = confirmation = null;
  }

  void syncCountdown(int remaining, {required bool newPair}) {
    if (status != 'ready' && status != 'pending') {
      countdown?.cancel();
      return;
    }
    // A poll sent before expiry can arrive after the last local tick.
    if (remaining <= 0 || (!newPair && seconds == 0)) {
      expireInvitation();
      return;
    }
    if (!newPair && countdown?.isActive == true) {
      // A delayed poll must not extend the current invitation.
      if (remaining < seconds) seconds = remaining;
      return;
    }
    countdown?.cancel();
    seconds = remaining;
    var lastTick = 0;
    countdown = Timer.periodic(const Duration(seconds: 1), (clock) {
      final elapsed = clock.tick - lastTick;
      lastTick = clock.tick;
      setState(() {
        seconds = (seconds - elapsed).clamp(0, seconds);
        if (seconds == 0) expireInvitation();
      });
    });
  }

  Future<void> request(String action, {String? disconnect}) async {
    final api = widget.api;
    if (api == null) {
      status = 'offline';
      return;
    }
    if (busy) return;
    timer?.cancel();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final path = 'events/${widget.event.id}/tv';
      if (disconnect != null) {
        await api.send('DELETE', '$path/$disconnect');
        if (!mounted) return;
      }
      final data = switch (action) {
        'open' => await api.send('POST', path),
        'approve' => await api.send('POST', '$path/$pairId', {
          'confirmation': confirmation,
        }),
        'close' => await api.send('DELETE', '$path/$pairId'),
        _ => await api.send('GET', '$path/$pairId'),
      };
      if (!mounted) return;
      screens = (data['screens'] as List? ?? []).cast<Map<String, dynamic>>();
      final newPair = pairId != data['id'];
      pairId = data['id'] ?? pairId;
      status = data['status'];
      confirmation = data['confirmation'];
      code = status == 'ready' ? data['code'] ?? code : null;
      syncCountdown(data['remaining'] ?? 0, newPair: newPair);
      if (status == 'ready' || status == 'pending' || screens.isNotEmpty) {
        timer = Timer(const Duration(seconds: 2), () => request('poll'));
      }
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      if (failure.status == 401) {
        widget.onExpired?.call();
        return;
      }
      countdown?.cancel();
      error = failure.message;
      status = 'error';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pending = status == 'pending';
    final active = status == 'active';
    final digits = pending ? confirmation : code;
    return AlertDialog(
      scrollable: true,
      icon: Icon(active ? Icons.connected_tv : Icons.tv_outlined),
      title: Text(
        pending
            ? 'Izinkan TV ini?'
            : active
            ? 'TV terhubung'
            : 'Kode TV',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.event.name, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          if (status == 'loading') const CircularProgressIndicator(),
          if (status == 'offline') const Text('Hubungkan aplikasi ke server.'),
          if (status == 'closed' && screens.isEmpty)
            const Text('Sesi TV berakhir.'),
          if (error != null) Text(error!, textAlign: TextAlign.center),
          if (pending)
            const Text(
              'Izinkan hanya jika angka di TV sama.',
              textAlign: TextAlign.center,
            ),
          if (digits != null && (pending || status == 'ready')) ...[
            SelectableText(
              digits,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              'Berlaku ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, "0")}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (active)
            const Text(
              'Tayangan aktif hingga 6 jam.',
              textAlign: TextAlign.center,
            ),
          if (screens.isNotEmpty) ...[
            const Divider(height: 28),
            for (final screen in screens)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(screen['label'], style: theme.textTheme.titleSmall),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => request('poll', disconnect: screen['id']),
                    child: const Text('Putuskan'),
                  ),
                ],
              ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
        if (!pending && status != 'loading' && status != 'offline')
          TextButton(
            onPressed: busy ? null : () => request('open'),
            child: Text(
              status == 'error'
                  ? 'Coba lagi'
                  : active
                  ? 'Tambah TV'
                  : 'Kode baru',
            ),
          ),
        if (pending)
          TextButton(
            onPressed: busy ? null : () => request('close'),
            child: const Text('Tolak'),
          ),
        if (pending)
          FilledButton(
            onPressed: busy ? null : () => request('approve'),
            child: const Text('Izinkan'),
          ),
      ],
    );
  }
}
