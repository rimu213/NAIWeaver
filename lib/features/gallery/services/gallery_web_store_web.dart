import 'dart:convert';
import 'package:indexed_db/indexed_db.dart' as idb;
import 'dart:typed_data';

const String _databaseName = 'naiweaver_gallery';
const String _storeName = 'images';

Future<idb.Database> _database() async {
  if (!idb.IdbFactory.supported) {
    throw StateError('IndexedDB is unavailable in this browser.');
  }
  final factory = idb.IdbFactory();
  return factory.open(
    _databaseName,
    version: 1,
    onUpgradeNeeded: (idb.VersionChangeEvent event) {
      final request = event.target as idb.Request;
      final db = request.result as idb.Database;
      if (!db.objectStoreNames!.contains(_storeName)) {
        db.createObjectStore(_storeName);
      }
    },
  );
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
