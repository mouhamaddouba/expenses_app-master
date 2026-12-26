// Pure Dart: shared by the in-app demo backend and backend/bin/server.dart.
// Keep this file free of Flutter imports.
import 'dart:convert';
import 'dart:typed_data';

/// One part of a multipart/form-data body.
class FormPart {
  FormPart({required this.name, required this.bytes, this.filename, this.contentType});

  final String name;
  final String? filename;
  final String? contentType;
  final Uint8List bytes;

  bool get isFile => filename != null;
  String get text => utf8.decode(bytes, allowMalformed: true);
}

/// Reads the boundary out of a `multipart/form-data; boundary=...` header.
String? boundaryOf(String? contentType) {
  if (contentType == null) return null;
  final match = RegExp(r'boundary="?([^";]+)"?').firstMatch(contentType);
  return match?.group(1);
}

/// A small, forgiving multipart/form-data parser.
List<FormPart> parseMultipart(List<int> body, String boundary) {
  final data = body is Uint8List ? body : Uint8List.fromList(body);
  final delimiter = ascii.encode('--$boundary');
  final parts = <FormPart>[];

  int indexOf(List<int> pattern, int start) {
    outer:
    for (var i = start; i <= data.length - pattern.length; i++) {
      for (var j = 0; j < pattern.length; j++) {
        if (data[i + j] != pattern[j]) continue outer;
      }
      return i;
    }
    return -1;
  }

  var cursor = indexOf(delimiter, 0);
  while (cursor != -1) {
    var start = cursor + delimiter.length;
    // "--" right after the delimiter closes the body.
    if (start + 1 < data.length && data[start] == 45 && data[start + 1] == 45) break;
    // Skip the line break after the delimiter.
    if (start + 1 < data.length && data[start] == 13 && data[start + 1] == 10) start += 2;
    final next = indexOf(delimiter, start);
    if (next == -1) break;
    var end = next;
    // Drop the line break before the next delimiter.
    if (end >= 2 && data[end - 2] == 13 && data[end - 1] == 10) end -= 2;

    final headerEnd = indexOf(const [13, 10, 13, 10], start);
    if (headerEnd != -1 && headerEnd < end) {
      final headerText = utf8.decode(data.sublist(start, headerEnd), allowMalformed: true);
      final headers = <String, String>{};
      for (final line in headerText.split('\r\n')) {
        final colon = line.indexOf(':');
        if (colon > 0) {
          headers[line.substring(0, colon).trim().toLowerCase()] = line.substring(colon + 1).trim();
        }
      }
      final disposition = headers['content-disposition'] ?? '';
      final name = RegExp(r'name="([^"]*)"').firstMatch(disposition)?.group(1);
      final filename = RegExp(r'filename="([^"]*)"').firstMatch(disposition)?.group(1);
      if (name != null) {
        parts.add(FormPart(
          name: name,
          filename: filename,
          contentType: headers['content-type'],
          bytes: Uint8List.fromList(data.sublist(headerEnd + 4, end)),
        ));
      }
    }
    cursor = next;
  }
  return parts;
}
