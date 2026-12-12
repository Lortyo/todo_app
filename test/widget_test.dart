import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/controllers/todo_controller.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/services/todo_storage.dart';

void main() {
  testWidgets('menambah, mencentang, membuka detail, dan menghapus tugas', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = TodoController(TodoStorage());
    await controller.load();
    await tester.pumpWidget(TodoApp(controller: controller));

    expect(find.text('Belum ada tugas di sini'), findsOneWidget);

    // Judul kosong ditolak.
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Judul wajib diisi'), findsOneWidget);

    // Simpan tugas baru.
    await tester.enterText(find.byKey(const Key('titleField')), 'Kerjakan UAS');
    await tester.enterText(find.byKey(const Key('noteField')), 'Bab state management');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Kerjakan UAS'), findsOneWidget);
    expect(find.text('1 tugas belum selesai'), findsOneWidget);

    // Centang selesai.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('0 tugas belum selesai'), findsOneWidget);

    // Buka detail, lalu hapus.
    await tester.tap(find.text('Kerjakan UAS'));
    await tester.pumpAndSettle();
    expect(find.text('Bab state management'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tugas di sini'), findsOneWidget);
  });
}