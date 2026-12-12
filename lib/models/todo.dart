/// Satu item to-do. Kelas ini immutable: setiap perubahan membuat objek baru
/// lewat [copyWith], sehingga state mudah dilacak.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.done = false,
    this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;
  final bool done;
  final DateTime? dueDate;
  final DateTime createdAt;

  /// Tenggat sudah lewat dan to-do belum selesai.
  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || done) return false;
    final today = DateTime(now.year, now.month, now.day);
    return due.isBefore(today);
  }

  Todo copyWith({
    String? title,
    String? note,
    bool? done,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      done: done ?? this.done,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'done': done,
    'dueDate': dueDate?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Todo.fromJson(Map<String, dynamic> json) {
    final due = json['dueDate'] as String?;
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      note: (json['note'] as String?) ?? '',
      done: (json['done'] as bool?) ?? false,
      dueDate: due == null ? null : DateTime.parse(due),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}