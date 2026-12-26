import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

const String _databaseName = 'naiweaver_gallery';
const String _storeName = 'images';

Future<html.Database> _database() async {
  final factory = html.window.indexedDB;
  if (factory == null) throw StateError('IndexedDB is unavailable in this browser.');
  final request = factory.open(
    _databaseName,
    version: 1,
    onUpgradeNeeded: (html.VersionChangeEvent event) {
      final db = (event.target as html.Request).result as html.Database;
      if (!db.objectStoreNames.contains(_storeName)) {
        db.createObjectStore(_storeName);
      }
    },
  );
  await request.onSuccess.first;
  return request.result as html.Database;
}

Future<void> saveWebGalleryImage({
  required String name,
  required Uint8List bytes,
  required DateTime date,
  required Map<String, dynamic> metadata,
}) async {
  final db = await _database();
  final tx = db.transaction(_storeName, 'readwrite');
  final store = tx.objectStore(_storeName);
  final record = jsonEncode({
    'name': name,
    'bytes': base64Encode(bytes),
    'date': date.millisecondsSinceEpoch,
    'metadata': metadata,
  });
  final completed = tx.onComplete.first;
  final request = store.put(record, name);
  await request.onSuccess.first;
  await completed;
  db.close();
}

Future<List<Map<String, dynamic>>> loadWebGalleryImages() async {
  final db = await _database();
  final tx = db.transaction(_storeName, 'readonly');
  final completed = tx.onComplete.first;
  final request = tx.objectStore(_storeName).getAll();
  await request.onSuccess.first;
  final values = request.result as List<dynamic>;
  final records = values
      .map((value) => Map<String, dynamic>.from(jsonDecode(value as String) as Map))
      .toList();
  await completed;
  db.close();
  records.sort((a, b) => (b['date'] as int).compareTo(a['date'] as int));
  return records;
}

Future<void> deleteWebGalleryImage(String name) async {
  final db = await _database();
  final tx = db.transaction(_storeName, 'readwrite');
  final completed = tx.onComplete.first;
  final request = tx.objectStore(_storeName).delete(name);
  await request.onSuccess.first;
  await completed;
  db.close();
}
