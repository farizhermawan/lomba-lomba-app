import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event.dart';
import '../viewmodels/event_view_model.dart';

class EventForm extends StatefulWidget {
  const EventForm({super.key, this.event});

  final Event? event;

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final formKey = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.event?.name);
  late final location = TextEditingController(text: widget.event?.location);
  late DateTime date = widget.event?.date ?? DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    name.dispose();
    location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.event == null ? 'Tambah acara' : 'Edit acara'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama acara'),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Nama acara wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: location,
                decoration: const InputDecoration(labelText: 'Lokasi'),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  MaterialLocalizations.of(context).formatShortDate(date),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (mounted && picked != null) setState(() => date = picked);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final error = await context
                      .read<EventViewModel?>()!
                      .saveEvent(
                        name.text,
                        date,
                        location.text,
                        id: widget.event?.id,
                      );
                  if (!context.mounted) return;
                  if (error != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(error)));
                    return;
                  }
                  Navigator.pop(context);
                },
                child: const Text('Simpan acara'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
