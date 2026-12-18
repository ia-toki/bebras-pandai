import 'package:bebras_pandai/features/material/menu/data/repositories/material.dart';
import 'package:bebras_pandai/features/material/viewer/presentation/pages/web_pdf_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const viewer = 'pdfjs/web/viewer.html';
  final base = Uri.parse('https://example.org/sub/app/#/material/siaga');

  test('all catalog links resolve to their own same-origin book', () async {
    final books =
        await MaterialRepository().getListMaterials(isGuest: true).single;
    expect(books, isNotEmpty);
    for (final book in books) {
      final byId = await catalogPdfSource(
        id: book.id,
        url: null,
        base: base,
        viewerPath: viewer,
      );
      final byUrl = await catalogPdfSource(
        id: null,
        url: book.url,
        base: base,
        viewerPath: viewer,
      );
      expect(byId, isNotNull);
      expect(byUrl, byId);
      expect(byId!.file, base.resolve('data/pdfs/${book.id}.pdf'));
      expect(byId.viewer.origin, base.origin);
      expect(byId.viewer.path, '/sub/app/$viewer');
      expect(byId.viewer.queryParameters['file'], byId.file.path);
      expect(byId.viewer.fragment, 'page=1');
    }
  });

  test('uncatalogued paths cannot select a local file', () async {
    final result = await catalogPdfSource(
      id: '../other',
      url: 'https://example.org/other.pdf',
      base: base,
      viewerPath: viewer,
    );
    expect(result, isNull);
  });
}
