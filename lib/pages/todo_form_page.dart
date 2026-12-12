import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../models/todo.dart';
import '../widgets/date_text.dart';

/// Halaman untuk menambah to-do baru, atau mengubah to-do jika [todo] diisi.
class TodoFormPage extends StatefulWidget {
  const TodoFormPage({super.key, required this.controller, this.todo});

  final TodoController controller;
  final Todo? todo;

  @override
  State<TodoFormPage> createState() => _TodoFormPageState();
}

class _TodoFormPageState extends State<TodoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _note;
  DateTime? _dueDate;

  bool get _editing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.todo?.title ?? '');
    _note = TextEditingController(text: widget.todo?.note ?? '');
    _dueDate = widget.todo?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.todo;
    if (existing == null) {
      await widget.controller.add(title: _title.text, note: _note.text, dueDate: _dueDate);
    } else {
      await widget.controller.update(
        existing.copyWith(
          title: _title.text.trim(),
          note: _note.text.trim(),
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final due = _dueDate;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Ubah Tugas' : 'Tugas Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('titleField'),
              controller: _title,
              autofocus: !_editing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('noteField'),
              controller: _note,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(due == null ? 'Tanpa tenggat' : 'Tenggat ${formatDate(due)}'),
              trailing: due == null
                  ? TextButton(onPressed: _pickDate, child: const Text('Pilih'))
                  : IconButton(
                      tooltip: 'Hapus tenggat',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _dueDate = null),
                    ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveButton'),
              onPressed: _save,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}