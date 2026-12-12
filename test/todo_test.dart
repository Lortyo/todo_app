import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/controllers/todo_controller.dart';
import 'package:todo_app/models/todo.dart';
import 'package:todo_app/services/todo_storage.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Todo bisa diubah ke JSON dan kembali lagi', () {
    final todo = Todo(
      id: '1',
      title: 'Belajar Flutter',
      note: 'Bab widget',
      dueDate: DateTime(2026, 12, 10),
      createdAt: DateTime(2026, 12, 8),
    );
    final copy = Todo.fromJson(todo.toJson());
    expect(copy.title, 'Belajar Flutter');
    expect(copy.note, 'Bab widget');
    expect(copy.dueDate, DateTime(2026, 12, 10));
    expect(copy.done, isFalse);
  });

  test('isOverdue hanya untuk tugas aktif yang tenggatnya lewat', () {
    final now = DateTime(2026, 12, 8, 10);
    final late = Todo(id: '1', title: 'A', dueDate: DateTime(2026, 12, 7), createdAt: now);
    expect(late.isOverdue(now), isTrue);
    expect(late.copyWith(done: true).isOverdue(now), isFalse);
    expect(late.copyWith(dueDate: DateTime(2026, 12, 8)).isOverdue(now), isFalse);
  });

  test('controller menambah, mencentang, memfilter, dan menyimpan', () async {
    final controller = TodoController(TodoStorage());
    await controller.load();

    final a = await controller.add(title: '  Tugas A ');
    await controller.add(title: 'Tugas B');
    expect(a.title, 'Tugas A');
    expect(controller.activeCount, 2);

    await controller.toggle(a.id);
    controller.setFilter(TodoFilter.done);
    expect(controller.visible.map((t) => t.title), ['Tugas A']);
    controller.setFilter(TodoFilter.active);
    expect(controller.visible.map((t) => t.title), ['Tugas B']);

    // Data tersimpan dan terbaca lagi oleh controller baru.
    final reloaded = TodoController(TodoStorage());
    await reloaded.load();
    expect(reloaded.all.length, 2);
    expect(reloaded.doneCount, 1);
  });

  test('hapus lalu batalkan mengembalikan posisi semula', () async {
    final controller = TodoController(TodoStorage());
    await controller.load();
    await controller.add(title: 'Satu');
    final dua = await controller.add(title: 'Dua');
    await controller.add(title: 'Tiga');

    final index = await controller.remove(dua.id);
    expect(controller.all.map((t) => t.title), ['Tiga', 'Satu']);
    await controller.restore(dua, index);
    expect(controller.all.map((t) => t.title), ['Tiga', 'Dua', 'Satu']);

    await controller.toggle(dua.id);
    await controller.clearDone();
    expect(controller.all.map((t) => t.title), ['Tiga', 'Satu']);
  });
}