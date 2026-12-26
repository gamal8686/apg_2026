import 'dart:developer' as developer;

import 'package:supabase_flutter/supabase_flutter.dart';

Future<String> createStorageImageUrl({
  required SupabaseClient client,
  required String? value,
  required String bucket,
}) async {
  final storedValue = value?.trim() ?? '';
  if (storedValue.isEmpty) return '';

  final uri = Uri.tryParse(storedValue);
  var objectPath = storedValue;

  if (uri != null && uri.hasScheme && uri.hasAuthority) {
    final segments = uri.pathSegments;
    final objectIndex = segments.indexOf('object');
    if (objectIndex < 0 ||
        objectIndex + 2 >= segments.length ||
        segments[objectIndex + 2] != bucket) {
      return storedValue;
    }
    objectPath = segments.skip(objectIndex + 3).join('/');
  } else if (storedValue.startsWith('$bucket/')) {
    objectPath = storedValue.substring(bucket.length + 1);
  }

  if (objectPath.isEmpty) return '';

  try {
    return await client.storage.from(bucket).createSignedUrl(objectPath, 3600);
  } on StorageException catch (error, stackTrace) {
    developer.log(
      'Failed to create a signed image URL for $bucket/$objectPath.',
      name: 'storage_image',
      error: error,
      stackTrace: stackTrace,
    );
    return '';
  }
}
