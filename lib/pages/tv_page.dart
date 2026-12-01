import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/event.dart';
import '../viewmodels/event_view_model.dart';
import 'bracket_page.dart';

class TvAccessPage extends StatefulWidget {
  const TvAccessPage({super.key, required this.event});

  final Event event;

  @override
  State<TvAccessPage> createState() => _TvAccessPageState();
}

class _TvAccessPageState extends State<TvAccessPage> {
  final _formKey = GlobalKey<FormState>();
  String _code = '';

  void openTv() {
    if (!_formKey.currentState!.validate()) return;
    final model = context.read<EventViewModel?>()!;
    final event = model.eventForTvCode(_code.trim());
    if (event == null) return;
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => TvPage(eventId: event.id)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mode TV')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.event.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.tv),
                  title: const Text('Kode tayang demo'),
                  trailing: SelectableText(widget.event.tvCode),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Masukkan kode tayang',
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.go,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 5,
                onChanged: (value) => _code = value,
                onFieldSubmitted: (_) => openTv(),
                validator: (value) {
                  final code = value ?? '';
                  if (code.length != 5) return 'Masukkan kode lima digit.';
                  if (context.read<EventViewModel?>()?.eventForTvCode(code) ==
                      null) {
                    return 'Kode tayang tidak ditemukan.';
                  }
                  return null;
                },
              ),
              FilledButton(
                onPressed: openTv,
                child: const Text('Buka tampilan TV'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class TvPage extends StatefulWidget {
  const TvPage({super.key, required this.eventId});

  final int eventId;

  @override
  State<TvPage> createState() => _TvPageState();
}

class _TvPageState extends State<TvPage> {
  late final Timer _rotation;
  final _scroll = ScrollController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _rotation = Timer.periodic(const Duration(seconds: 15), (_) {
      final count =
          context
              .read<EventViewModel?>()
              ?.competitions(widget.eventId)
              .length ??
          0;
      if (count < 2) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      setState(() => _index = (_index + 1) % count);
    });
  }

  @override
  void dispose() {
    _rotation.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<EventViewModel?>(
    builder: (context, model, _) {
      final event = model?.event(widget.eventId);
      if (model == null || event == null) return const SizedBox.shrink();
      final competitions = model.competitions(widget.eventId);
      final current = competitions.isEmpty
          ? null
          : competitions[_index % competitions.length];
      final bracket = current == null ? null : model.bracket(current.id);
      return Scaffold(
        appBar: AppBar(title: Text(event.name)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Tampilan TV demo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (current == null)
                  const Text('Belum ada lomba untuk ditayangkan.')
                else ...[
                  Text(
                    current.name,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  if (competitions.length > 1)
                    Text(
                      'Lomba ${_index % competitions.length + 1} dari ${competitions.length} · Berganti setiap 15 detik',
                    ),
                  if (bracket == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text('Bagan belum dibuat.'),
                    )
                  else
                    ...bracketSections(context, model, current.id, bracket),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
