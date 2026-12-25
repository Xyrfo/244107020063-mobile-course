import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/core/format.dart';

void main() {
  test('formatTanggal memakai nama bulan Indonesia', () {
    expect(formatTanggal(DateTime(2026, 12, 24)), '24 Desember 2026');
    expect(formatTanggal(DateTime(2026, 1, 5)), '5 Januari 2026');
  });

  test('formatTanggal mengembalikan strip untuk null', () {
    expect(formatTanggal(null), '-');
  });

  test('formatJam memakai dua digit', () {
    expect(formatJam(DateTime(2026, 1, 1, 9, 5)), '09.05');
    expect(formatJam(DateTime(2026, 1, 1, 21, 40)), '21.40');
  });

  test('sapaanWaktu mengikuti rentang jam', () {
    expect(sapaanWaktu(8), 'Selamat pagi');
    expect(sapaanWaktu(13), 'Selamat siang');
    expect(sapaanWaktu(17), 'Selamat sore');
    expect(sapaanWaktu(20), 'Selamat malam');
  });
}
