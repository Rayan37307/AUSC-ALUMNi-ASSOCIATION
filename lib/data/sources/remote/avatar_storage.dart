import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Stores alumni profile photos in the public `avatars` bucket.
///
/// The picture is already resized and compressed on the device before it gets
/// here (see the image picker settings in the Add Alumni screen), so each file
/// is only a few tens of kilobytes.
class AvatarStorage {
  static const String bucket = 'avatars';

  static String _contentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  /// Uploads [bytes] to the signed-in member's folder and returns the public
  /// URL. The folder name must match the user id (enforced by storage rules).
  static Future<String> upload({
    required Uint8List bytes,
    required String userId,
    String extension = 'jpg',
  }) async {
    final storage = Supabase.instance.client.storage;
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: _contentType(extension),
        upsert: false,
      ),
    );
    return storage.from(bucket).getPublicUrl(path);
  }

  /// Removes the file behind a public URL. Failures are ignored: the record is
  /// already saved, and a leftover file does no harm.
  static Future<void> remove(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      final uri = Uri.tryParse(url);
      final marker = '/$bucket/';
      final index = uri?.path.indexOf(marker) ?? -1;
      if (uri == null || index == -1) return;
      final objectPath = uri.path.substring(index + marker.length);
      if (objectPath.isEmpty) return;
      await Supabase.instance.client.storage.from(bucket).remove([objectPath]);
    } catch (_) {
      // The file may already be gone or belong to another member.
    }
  }
}
