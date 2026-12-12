import 'package:flutter/material.dart';

import '../controllers/todo_controller.dart';
import '../models/todo.dart';
import '../widgets/todo_tile.dart';
import 'todo_detail_page.dart';
import 'todo_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final TodoController controller;

  Future<void> _openForm(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => TodoFormPage(controller: controller)));
  }

  void _openDetail(BuildContext context, Todo todo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TodoDetailPage(controller: controller, todoId: todo.id),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Todo todo) async {
    final messenger = ScaffoldMessenger.of(context);
    final index = await controller.remove(todo.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${todo.title}" dihapus'),
          action: SnackBarAction(
            label: 'Batalkan',
            onPressed: () => controller.restore(todo, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final todos = controller.visible;
        return Scaffold(
          appBar: AppBar(
            title: const Text('To-Do List'),
            actions: [
              if (controller.doneCount > 0)
                IconButton(
                  tooltip: 'Hapus yang selesai',
                  icon: const Icon(Icons.cleaning_services_outlined),
                  onPressed: controller.clearDone,
                ),
            ],
          ),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: SegmentedButton<TodoFilter>(
                        segments: const [
                          ButtonSegment(value: TodoFilter.all, label: Text('Semua')),
                          ButtonSegment(value: TodoFilter.active, label: Text('Aktif')),
                          ButtonSegment(value: TodoFilter.done, label: Text('Selesai')),
                        ],
                        selected: {controller.filter},
                        onSelectionChanged: (value) => controller.setFilter(value.first),
                      ),
                    ),
                    Text('${controller.activeCount} tugas belum selesai'),
                    const SizedBox(height: 8),
                    Expanded(
                      child: todos.isEmpty
                          ? const Center(child: Text('Belum ada tugas di sini'))
                          : ListView.separated(
                              itemCount: todos.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final todo = todos[index];
                                return TodoTile(
                                  todo: todo,
                                  onToggle: () => controller.toggle(todo.id),
                                  onTap: () => _openDetail(context, todo),
                                  onDelete: () => _delete(context, todo),
                                );
                              },
                            ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
          ),
        );
      },
    );
  }
}