import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../../../../services/firebase_service.dart';

typedef LearningMaterial = ({
  String id,
  String group,
  String title,
  String url,
  int? year,
});

final _bookYear = RegExp(r'(?:^|\D)((?:19|20)\d{2})(?!\d)');

LearningMaterial materialFromDocument(String id, Map<String, dynamic> data) {
  final title = data['title'] as String;
  // Older Firestore records only identify the book year in the title or ID.
  final year = int.tryParse(data['year']?.toString() ?? '') ??
      int.tryParse(_bookYear.firstMatch('$title $id')?.group(1) ?? '');
  return (
    id: id,
    group: data['challenge_group'] as String,
    title: title,
    url: data['url'] as String,
    year: year,
  );
}

List<LearningMaterial> newestMaterialsFirst(Iterable<LearningMaterial> books) {
  final result = books.toList();
  // Stable sorting preserves category order for a given year.
  mergeSort(result, compare: (a, b) => (b.year ?? 0).compareTo(a.year ?? 0));
  return result;
}

@injectable
class MaterialRepository {
  Stream<List<LearningMaterial>> getListMaterials({
    required bool isGuest,
  }) async* {
    if (isGuest) {
      final source = await rootBundle.loadString('assets/pdfs/index.json');
      final catalog = jsonDecode(source) as Map<String, dynamic>;
      final books =
          (catalog['books'] as List<dynamic>).cast<Map<String, dynamic>>();
      yield newestMaterialsFirst(books.map((book) {
        final group = book['group'] as String;
        final year = book['year'] as int;
        final label = group == 'sikecil'
            ? 'SiKecil'
            : '${group[0].toUpperCase()}${group.substring(1)}';
        return (
          id: '${group}_$year-buku-bebras',
          group: group,
          year: year,
          title: 'Buku Bebras $year - $label',
          url: book['url'] as String,
        );
      }));
      return;
    }

    final db = FirebaseFirestore.instance;
    db.settings = FirebaseService.settings;
    yield* db.collection('learning_material').snapshots().map((snapshot) {
      return newestMaterialsFirst(
        snapshot.docs.map((doc) => materialFromDocument(doc.id, doc.data())),
      );
    });
  }
}
