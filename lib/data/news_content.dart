import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

const _newsDeltaFormat = 'quill_delta_v1';

Document newsDocumentFromBody(String body) {
  final trimmedBody = body.trimLeft();
  if (trimmedBody.startsWith('{')) {
    final decoded = jsonDecode(trimmedBody);
    if (decoded is Map<String, dynamic> &&
        decoded['format'] == _newsDeltaFormat) {
      final operations = decoded['ops'];
      if (operations is! List) {
        throw const FormatException('Format isi berita tidak valid.');
      }
      return Document.fromJson(operations);
    }
  }

  final operations = <Map<String, dynamic>>[];
  for (final line in body.split('\n')) {
    final trimmedLine = line.trimRight();
    if (trimmedLine.isEmpty) {
      operations.add({'insert': '\n'});
    } else if (trimmedLine.startsWith('### ')) {
      operations.add({
        'insert': '${trimmedLine.substring(4)}\n',
        'attributes': {'header': 3},
      });
    } else if (trimmedLine.startsWith('- ')) {
      operations.add({
        'insert': '${trimmedLine.substring(2)}\n',
        'attributes': {'list': 'bullet'},
      });
    } else {
      operations.add({'insert': '$trimmedLine\n'});
    }
  }

  return Document.fromJson(operations);
}

String newsBodyFromDocument(Document document) => jsonEncode({
  'format': _newsDeltaFormat,
  'ops': document.toDelta().toJson(),
});

String newsBodyPlainText(String body) =>
    newsDocumentFromBody(body).toPlainText().trim();
