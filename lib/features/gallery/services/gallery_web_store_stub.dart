import 'dart:typed_data';

Future<void> saveWebGalleryImage({
  required String name,
  required Uint8List bytes,
  required DateTime date,
  required Map<String, dynamic> metadata,
}) async {}

Future<List<Map<String, dynamic>>> loadWebGalleryImages() async => [];

Future<void> deleteWebGalleryImage(String name) async {}
