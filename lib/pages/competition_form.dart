import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../models/competition.dart';
import '../viewmodels/event_view_model.dart';

class CompetitionForm extends StatefulWidget {
  const CompetitionForm({super.key, required this.eventId, this.competition});
  final int eventId;
  final Competition? competition;
  @override
  State<CompetitionForm> createState() => _CompetitionFormState();
}

class _CompetitionFormState extends State<CompetitionForm> {
  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(
    text: widget.competition?.name,
  );
  late bool team = widget.competition?.team ?? false;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final name = nameController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          widget.competition == null ? 'Tambahkan lomba?' : 'Simpan perubahan?',
        ),
        content: Text(
          '$name\nJenis peserta: ${team ? 'Tim' : 'Individu'}\nFormat: Sistem gugur tunggal',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.competition == null ? 'Tambahkan' : 'Simpan'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final model = context.read<EventViewModel?>()!;
    final error = await model.saveCompetition(
      widget.eventId,
      name,
      team,
      id: widget.competition?.id,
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
      title: Text(widget.competition == null ? 'Tambah lomba' : 'Edit lomba'),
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
                widget.competition == null ? 'Lomba baru' : 'Perubahan lomba',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Isi nama lomba, lalu pilih peserta individu atau tim.',
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: nameController,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama lomba',
                  hintText: 'Contoh: Balap Kelereng',
                ),
                validator: (value) =>
                    context.read<EventViewModel?>()!.validateCompetition(
                      widget.eventId,
                      value,
                      id: widget.competition?.id,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Jenis peserta',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Individu'),
                    icon: Icon(Icons.person_outline),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Tim'),
                    icon: Icon(Icons.groups_outlined),
                  ),
                ],
                selected: {team},
                onSelectionChanged: (value) =>
                    setState(() => team = value.single),
              ),
              const SizedBox(height: 24),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.account_tree_outlined),
                  title: Text('Sistem gugur tunggal'),
                  subtitle: Text('Pemenang maju ke babak berikutnya.'),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: save,
                icon: const Icon(Icons.add),
                label: const Text('Simpan lomba'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
