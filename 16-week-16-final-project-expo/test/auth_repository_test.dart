import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/data/datasources/token_store.dart';
import 'package:campus_notify/features/auth/data/repositories/auth_repository_impl.dart';

void main() {
  final repository = AuthRepositoryImpl(TokenStore());

  test('login menolak email tidak valid', () async {
    final result = await repository.login(
      email: 'bukan-email',
      password: 'rahasia',
    );
    expect(result.session, isNull);
    expect(result.failure, isA<AuthFailure>());
  });

  test('login menolak password kurang dari enam karakter', () async {
    final result = await repository.login(
      email: 'mahasiswa@polinema.ac.id',
      password: '12345',
    );
    expect(result.session, isNull);
    expect(result.failure, isA<AuthFailure>());
  });

  test('login valid mengembalikan sesi', () async {
    final result = await repository.login(
      email: 'mahasiswa@polinema.ac.id',
      password: 'password',
    );
    expect(result.failure, isNull);
    expect(result.session, isNotNull);
    expect(result.session!.access, contains('mahasiswa@polinema.ac.id'));
  });

  test('refresh menolak token kosong', () async {
    final result = await repository.refresh('');
    expect(result.access, isNull);
    expect(result.failure, isA<AuthFailure>());
  });

  test('refresh token valid mengembalikan access baru', () async {
    final result = await repository.refresh('refresh-token');
    expect(result.failure, isNull);
    expect(result.access, startsWith('mock-access-renewed-'));
  });
}
