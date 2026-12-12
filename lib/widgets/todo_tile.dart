import 'package:flutter/material.dart';

import '../models/todo.dart';
import 'date_text.dart';

class TodoTile extends StatelessWidget {
  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final overdue = todo.isOverdue(DateTime.now());
    final due = todo.dueDate;

    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: todo.done, onChanged: (_) => onToggle()),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.done ? TextDecoration.lineThrough : null,
            color: todo.done ? scheme.outline : null,
          ),
        ),
        subtitle: due == null
            ? null
            : Text(
                overdue ? 'Terlambat, tenggat ${formatDate(due)}' : 'Tenggat ${formatDate(due)}',
                style: TextStyle(color: overdue ? scheme.error : null),
              ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}