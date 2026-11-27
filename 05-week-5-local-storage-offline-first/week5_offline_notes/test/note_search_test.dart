import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/data/local/note.dart';
import 'package:week5_offline_notes/data/providers.dart';
import 'package:week5_offline_notes/data/repositories/note_repository.dart';
import 'package:week5_offline_notes/domain/filter_notes.dart';
import 'package:week5_offline_notes/pages/notes_page.dart';

class _FakeNoteRepository extends NoteRepository {
  _FakeNoteRepository(this.notes)
    : super(openDb: () => throw UnimplementedError());

  final List<Note> notes;

  @override
  Future<List<Note>> fetchNotes() async => notes;
}

void main() {
  final notes = [
    Note(title: 'Belanja Bulanan', updatedAt: DateTime(2026, 10, 1)),
    Note(title: 'Jadwal Kuliah', updatedAt: DateTime(2026, 10, 2)),
    Note(title: 'Belanja sayur', updatedAt: DateTime(2026, 10, 3)),
  ];

  test('pencarian judul mengabaikan kapital dan spasi tepi', () {
    final result = filterNotesByTitle(notes, '  belanja ');

    expect(result.map((note) => note.title), [
      'Belanja Bulanan',
      'Belanja sayur',
    ]);
  });

  test('query yang tidak cocok menghasilkan daftar kosong', () {
    expect(filterNotesByTitle(notes, 'zzz-tidak-ada'), isEmpty);
  });

  test('query kosong mengembalikan semua catatan tanpa mengubah urutan', () {
    expect(filterNotesByTitle(notes, '  '), same(notes));
  });

  test('pencarian tidak mencocokkan isi catatan', () {
    final note = notes.first.copyWith(body: 'hanya-ada-di-isi');

    expect(filterNotesByTitle([note], 'hanya-ada-di-isi'), isEmpty);
  });

  testWidgets('empty state muncul saat pencarian tidak menemukan judul', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(_FakeNoteRepository(notes)),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tidak ditemukan');
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
    expect(find.text('Belanja Bulanan'), findsNothing);
  });
}
