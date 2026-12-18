import 'package:sqflite/sqflite.dart';

import 'local_database.dart';

class GuidelineChunk {
  const GuidelineChunk({
    required this.id,
    required this.language,
    required this.topic,
    required this.body,
    required this.source,
  });

  final String id;
  final String language;
  final String topic;
  final String body;
  final String source;

  factory GuidelineChunk.fromRow(Map<String, Object?> row) => GuidelineChunk(
        id: row['id']! as String,
        language: row['language']! as String,
        topic: row['topic']! as String,
        body: row['body']! as String,
        source: row['source']! as String,
      );
}

class VerifiedFacility {
  const VerifiedFacility({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
}

class GuidelineRepository {
  const GuidelineRepository();

  Future<List<GuidelineChunk>> search(String query,
      {String? language, int limit = 3}) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return const [];
    final db = await LocalDatabase.instance.database;
    if (await _hasFts(db)) {
      try {
        final terms = cleaned
            .split(RegExp(r'\s+'))
            .where((term) => term.isNotEmpty)
            .map((term) => '"${term.replaceAll('"', '')}"*')
            .join(' AND ');
        final rows = await db.rawQuery(
          'SELECT c.id, c.language, c.topic, c.body, c.source '
          'FROM guideline_fts f JOIN guideline_chunks c ON c.id=f.id '
          'WHERE guideline_fts MATCH ? AND c.reviewed=1 '
          '${language == null ? '' : 'AND c.language=? '}LIMIT ?',
          [terms, if (language != null) language, limit],
        );
        return rows.map(GuidelineChunk.fromRow).toList();
      } on DatabaseException {
        // Use the non-FTS fallback for words unsupported by the FTS tokenizer.
      }
    }
    final rows = await db.query(
      'guideline_chunks',
      where:
          'reviewed=1 AND body LIKE ?${language == null ? '' : ' AND language=?'}',
      whereArgs: ['%$cleaned%', if (language != null) language],
      limit: limit,
    );
    return rows.map(GuidelineChunk.fromRow).toList();
  }

  Future<bool> _hasFts(Database db) async {
    final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='guideline_fts'");
    return result.isNotEmpty;
  }
}

class FacilityRepository {
  const FacilityRepository();

  Future<List<VerifiedFacility>> listVerified({int limit = 20}) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(
      'facilities',
      columns: ['id', 'name', 'address', 'phone'],
      where: 'verified=1',
      orderBy: 'name COLLATE NOCASE',
      limit: limit,
    );
    return rows
        .map((row) => VerifiedFacility(
              id: row['id']! as String,
              name: row['name']! as String,
              address: row['address']! as String,
              phone: row['phone']! as String,
            ))
        .toList();
  }
}
