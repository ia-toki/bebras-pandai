import 'package:bebras_pandai/features/material/menu/data/repositories/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('guest catalog and filtered books are newest first', () async {
    final books =
        await MaterialRepository().getListMaterials(isGuest: true).single;
    final years = books.map((book) => book.year!).toList();
    expect(years, isNotEmpty);
    expect(years, [...years]..sort((a, b) => b.compareTo(a)));

    final siaga = books.where((book) => book.group == 'siaga');
    expect(siaga.first.year, greaterThan(siaga.last.year!));
  });

  test('Firestore books use the edition year and keep undated items last', () {
    LearningMaterial book(String id, String title, {int? year}) {
      return materialFromDocument(id, {
        'title': title,
        'challenge_group': 'siaga',
        'url': 'https://bebras.or.id/uploads/2024/book.pdf',
        if (year != null) 'year': year,
      });
    }

    final books = newestMaterialsFirst([
      book('guide', 'Panduan'),
      book('siaga_2018-buku-bebras', 'Buku Bebras'),
      book('first', 'Buku Bebras 2020 - Siaga'),
      book('latest', 'Buku Bebras', year: 2021),
      book('second', 'Buku Bebras 2020 - Siaga'),
    ]);

    expect(books.map((book) => book.id), [
      'latest',
      'first',
      'second',
      'siaga_2018-buku-bebras',
      'guide',
    ]);
  });
}
