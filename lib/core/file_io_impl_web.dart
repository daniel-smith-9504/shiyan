import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Web 端实现：导出走浏览器下载，导入走文件选择框。
Future<String> saveTextFile(String filename, String content) async {
  final blob = web.Blob(
    <JSAny>[content.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return filename;
}

Future<String?> pickTextFile() async {
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = '.json,application/json'
    ..style.display = 'none';
  web.document.body?.append(input);

  final completer = Completer<String?>();
  void finish(String? value) {
    if (!completer.isCompleted) completer.complete(value);
    input.remove();
  }

  input.onchange = ((web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      finish(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      finish(null);
      return;
    }
    final reader = web.FileReader();
    reader.onload = ((web.Event _) {
      final result = reader.result;
      finish(result == null ? null : (result as JSString).toDart);
    }).toJS;
    reader.onerror = ((web.Event _) => finish(null)).toJS;
    reader.readAsText(file);
  }).toJS;

  input.click();
  return completer.future;
}

bool get isSupported => true;
