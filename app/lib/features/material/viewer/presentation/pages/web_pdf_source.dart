import 'dart:convert';

import 'package:flutter/services.dart';

typedef WebPdfSource = ({Uri viewer, Uri file});

/// Existing bookmarks can contain the original external URL, including spaces.
/// Only catalog entries can select a file in the bundled reader.
Future<WebPdfSource?> catalogPdfSource({
  required String? id,
  required String? url,
  required Uri base,
  required String viewerPath,
}) async {
  if (viewerPath.isEmpty) return null;
  final source = await rootBundle.loadString('assets/pdfs/index.json');
  final catalog = jsonDecode(source) as Map<String, dynamic>;
  final books =
      (catalog['books'] as List<dynamic>).cast<Map<String, dynamic>>();
  for (final book in books) {
    final bookId = "${book['group']}_${book['year']}-buku-bebras";
    if (bookId != id && book['url'] != url) continue;
    final file = base.resolve('data/pdfs/$bookId.pdf');
    return (
      // Shared PDF fingerprints can restore a page from a different book.
      viewer: base.resolve(viewerPath).replace(
        queryParameters: {'file': file.path},
        fragment: 'page=1',
      ),
      file: file,
    );
  }
  return null;
}
