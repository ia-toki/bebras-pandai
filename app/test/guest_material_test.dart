import 'package:bebras_pandai/features/material/menu/data/repositories/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('guests can list public books without initializing Firebase', () async {
    final books =
        await MaterialRepository().getListMaterials(isGuest: true).single;

    expect(books.map((book) => book.group).toSet(),
        containsAll(['sikecil', 'siaga', 'penggalang', 'penegak']));
    expect(books.map((book) => book.id).toSet(), hasLength(books.length));
    for (final book in books) {
      final url = Uri.parse(book.url);
      expect(url.scheme, 'https');
      expect(url.host, 'bebras.or.id');
      expect(url.path, endsWith('.pdf'));
    }
  });
}
