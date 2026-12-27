import 'dart:convert';
import 'package:indexed_db/indexed_db.dart' as idb;
import 'dart:typed_data';

const String _databaseName = 'naiweaver_gallery';
const String _storeName = 'images';

Future<idb.Database> _database() async {
  if (!idb.IdbFactory.supported) {
    throw StateError('IndexedDB is unavailable in this browser.');
  }
  // openCreate is the package's supported helper for opening the database
  // and ensuring the object store exists. Avoid manually casting the
  // version-change event target, which is a JS interop wrapper on web.
  final factory = idb.IdbFactory();
  final result = await factory.openCreate(_databaseName, _storeName);
  return result.database;
}

Future<void> saveWebGalleryImage({
  required String name,
  required Uint8List bytes,
  required DateTime date,
  required Map<String, dynamic> metadata,
}) async {
  final db = await _database();
  try {
    final tx = db.transaction(_storeName, 'readwrite');
    final completed = tx.completed;
    await tx.objectStore(_storeName).put(
      jsonEncode({
        'name': name,
        'bytes': base64Encode(bytes),
        'date': date.millisecondsSinceEpoch,
        'metadata': metadata,
      }),
      name,
    );
    await completed;
  } finally {
    db.close();
  }
}

Future<List<Map<String, dynamic>>> loadWebGalleryImages() async {
  final db = await _database();
  try {
    final tx = db.transaction(_storeName, 'readonly');
    final completed = tx.completed;
    final request = tx.objectStore(_storeName).getAll(null);
    await request.onSuccess.first;
    final values = request.result as List<dynamic>;
    final records = values
        .map((value) => Map<String, dynamic>.from(
            jsonDecode(value as String) as Map))
        .toList();
    await completed;
    records.sort((a, b) => (b['date'] as int).compareTo(a['date'] as int));
    return records;
  } finally {
    db.close();
  }
}

Future<void> deleteWebGalleryImage(String name) async {
  final db = await _database();
  try {
    final tx = db.transaction(_storeName, 'readwrite');
    final completed = tx.completed;
    await tx.objectStore(_storeName).delete(name);
    await completed;
  } finally {
    db.close();
  }
}
