// test/troubleshoot_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grow_stroberi/core/db/app_db.dart';
import 'package:grow_stroberi/features/troubleshoot/data/troubleshoot_repository.dart';
import 'package:grow_stroberi/features/troubleshoot/presentation/pages/troubleshoot_page.dart';

void main() {
  late AppDatabase db;
  late TroubleshootRepository repository;

  setUp(() {
    db = AppDatabase.inMemoryTesting();
    repository = TroubleshootRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  // TEST: Memuat data masalah
  test('Repository: load initial troubleshoot data', () async {
    final problems = await repository.getAllTroubleshoots();

    expect(problems.length, 4);
    expect(problems.first.title, 'Kutu Putih (Mealybug)');
  });

  // TEST: Pencarian data
  test('Repository: search troubleshoot data', () async {
    var results = await repository.searchTroubleshoots('Kutu');
    expect(results.length, 1);

    results = await repository.searchTroubleshoots('Menguning');
    expect(results.length, 1);

    results = await repository.searchTroubleshoots('TidakAda');
    expect(results.length, 0);
  });

  // TEST WIDGET: Menampilkan halaman awal
  testWidgets('TroubleshootPage shows initial data', (tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: const MaterialApp(
          home: Scaffold(body: TroubleshootPage()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Kutu Putih (Mealybug)'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
