import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Web 端实现：分享走浏览器下载。
Future<String> shareTextFile(String filename, String content) async {
  final blob = web.Blob(
    <JSAny>[content.toJS].toJS,
    web.BlobPropertyBag(type: 'text/plain;charset=utf-8'),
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

/// 纯文本分享：浏览器里没有可靠的系统分享面板，改为下载成文本文件。
Future<String> shareText(String text, {String? filename}) =>
    shareTextFile(filename ?? 'share.txt', text);

bool get isSupported => true;
