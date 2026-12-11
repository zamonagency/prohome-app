import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

/// Detects the real image format from magic bytes.
/// Returns `(extension, mime)` or `null` if unknown.
(String, String)? sniffImage(List<int> b) {
  if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
    return ('jpg', 'image/jpeg');
  }
  if (b.length >= 8 &&
      b[0] == 0x89 &&
      b[1] == 0x50 &&
      b[2] == 0x4E &&
      b[3] == 0x47) {
    return ('png', 'image/png');
  }
  if (b.length >= 12 &&
      b[0] == 0x52 &&
      b[1] == 0x49 &&
      b[2] == 0x46 &&
      b[3] == 0x46 &&
      b[8] == 0x57 &&
      b[9] == 0x45 &&
      b[10] == 0x42 &&
      b[11] == 0x50) {
    return ('webp', 'image/webp');
  }
  return null;
}

/// File name whose extension matches the bytes. `image_picker` re-encodes
/// opaque PNGs as JPEG but keeps the `.png` name, and the server rejects
/// such a mismatch ("Rasm tarkibi yaroqsiz…").
String imageFileName(List<int> bytes, String filename) {
  final kind = sniffImage(bytes);
  if (kind == null) return filename;
  final dot = filename.lastIndexOf('.');
  final base = dot > 0 ? filename.substring(0, dot) : filename;
  final ext = dot > 0 ? filename.substring(dot + 1).toLowerCase() : '';
  final same = ext == kind.$1 || (kind.$1 == 'jpg' && ext == 'jpeg');
  return same ? filename : '$base.${kind.$1}';
}

MultipartFile imageMultipart(List<int> bytes, String filename) {
  final kind = sniffImage(bytes);
  return MultipartFile.fromBytes(
    bytes,
    filename: imageFileName(bytes, filename),
    contentType: kind == null ? null : MediaType.parse(kind.$2),
  );
}

Future<MultipartFile> imageMultipartFromPath(String path) async =>
    imageMultipart(await File(path).readAsBytes(), path.split('/').last);
