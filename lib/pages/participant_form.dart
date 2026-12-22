import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../models/participant.dart';
import '../viewmodels/event_view_model.dart';

class ParticipantForm extends StatefulWidget {
  const ParticipantForm({
    super.key,
    required this.team,
    required this.competitionId,
    this.participant,
  });
  final bool team;
  final int competitionId;
  final Participant? participant;

  @override
  State<ParticipantForm> createState() => _ParticipantFormState();
}

class _ParticipantFormState extends State<ParticipantForm> {
  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(
    text: widget.participant?.name,
  );

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final name = nameController.text.trim();
    final model = context.read<EventViewModel?>()!;
    final error = await model.saveParticipant(
      widget.competitionId,
      name,
      id: widget.participant?.id,
    );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        '${widget.participant == null ? 'Tambah' : 'Edit'} ${widget.team ? 'tim' : 'peserta'}',
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.team ? 'Nama tim' : 'Nama peserta',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => save(),
                decoration: InputDecoration(
                  labelText: widget.team ? 'Nama tim' : 'Nama peserta',
                  hintText: widget.team ? 'Contoh: Tim Melati' : 'Contoh: Andi',
                ),
                validator: (value) =>
                    context.read<EventViewModel?>()!.validateParticipant(
                      widget.competitionId,
                      value,
                      id: widget.participant?.id,
                    ),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: save, child: const Text('Simpan')),
            ],
          ),
        ),
      ),
    ),
  );
}
