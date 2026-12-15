import 'package:flutter/material.dart';

import '../models/event.dart';

class TvCodePage extends StatelessWidget {
  const TvCodePage({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final code = event.tvCode;
    return Scaffold(
      appBar: AppBar(title: const Text('Kode TV')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                event.name,
                style: theme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(code == null ? 'Kode demo' : 'Kode tayang'),
              SelectableText(
                code ?? (10000 + event.id % 90000).toString(),
                style: theme.displayMedium,
              ),
              const SizedBox(height: 16),
              Text(
                code == null
                    ? 'Acara ini masih tersimpan di HP. Kode demo tidak berlaku di web TV.'
                    : 'Masukkan kode ini di halaman Mode TV pada browser TV.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
