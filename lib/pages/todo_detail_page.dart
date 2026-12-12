import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../widgets/date_text.dart';
import 'todo_form_page.dart';

class TodoDetailPage extends StatelessWidget {
  const TodoDetailPage({super.key, required this.controller, required this.todoId});

  final TodoController controller;
  final String todoId;

  Future<void> _confirmDelete(BuildContext context) async {
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: const Text('Tugas yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.remove(todoId);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final todo = controller.byId(todoId);
        if (todo == null) {
          return const Scaffold(body: Center(child: Text('Tugas tidak ditemukan')));
        }
        final due = todo.dueDate;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Tugas'),
            actions: [
              IconButton(
                tooltip: 'Ubah',
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TodoFormPage(controller: controller, todo: todo),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(todo.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Chip(
                avatar: Icon(todo.done ? Icons.check_circle : Icons.radio_button_unchecked),
                label: Text(todo.done ? 'Selesai' : 'Belum selesai'),
              ),
              const SizedBox(height: 16),
              Text(todo.note.isEmpty ? 'Tidak ada catatan.' : todo.note),
              const Divider(height: 32),
              Text('Tenggat: ${due == null ? '-' : formatDate(due)}'),
              Text('Dibuat: ${formatDate(todo.createdAt)}'),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () => controller.toggle(todo.id),
                icon: Icon(todo.done ? Icons.undo : Icons.check),
                label: Text(todo.done ? 'Tandai belum selesai' : 'Tandai selesai'),
              ),
            ],
          ),
        );
      },
    );
  }
}