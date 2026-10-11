import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week4_api/data/providers.dart';
import 'package:week4_api/main.dart';
import 'package:week4_api/pages/post_list_page.dart';

import 'support/fakes.dart';

Widget appWith(FakePostRepository repo, Widget home) => ProviderScope(
  overrides: [postRepositoryProvider.overrideWithValue(repo)],
  child: MaterialApp(home: home),
);

void main() {
  testWidgets('loading lalu success menampilkan judul post', (tester) async {
    await tester.pumpWidget(
      appWith(FakePostRepository(items: [samplePost(1)]), const PostListPage()),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Judul 1'), findsOneWidget);
  });

  testWidgets('empty state saat server mengirim daftar kosong', (tester) async {
    await tester.pumpWidget(
      appWith(FakePostRepository(items: const []), const PostListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data dari server.'), findsOneWidget);
  });

  testWidgets('error state menampilkan pesan ramah + Coba lagi', (
    tester,
  ) async {
    await tester.pumpWidget(
      appWith(FakePostRepository(throwError: true), const PostListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('halaman paged menampilkan footer "Semua data termuat."', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postRepositoryProvider.overrideWithValue(
            FakePostRepository(totalItems: 3),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Judul 3'), findsOneWidget);
    expect(find.text('Semua data termuat.'), findsOneWidget);
  });

  testWidgets('tap post membuka /post/:id dengan komentar', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postRepositoryProvider.overrideWithValue(
            FakePostRepository(totalItems: 3),
          ),
          commentRepositoryProvider.overrideWithValue(FakeCommentRepository()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Judul 2'));
    await tester.pumpAndSettle();

    expect(find.text('Post #2'), findsOneWidget);
    expect(find.text('Isi 2'), findsOneWidget);
    expect(find.text('Belum ada komentar.'), findsOneWidget);
  });
}
