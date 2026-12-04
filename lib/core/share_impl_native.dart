import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// 原生端实现：写入应用外部目录，并调起系统分享面板。
Future<String> shareTextFile(String filename, String content) async {
  final dir = await _exportDir();
  final file = File('${dir.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(content, flush: true);
  await _offerShare(file, filename);
  return file.path;
}

/// 分享纯文本：直接调起系统分享面板，失败时把内容写进文件兜底。
Future<String> shareText(String text, {String? filename}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: filename,
      ),
    );
    return '已调起系统分享';
  } catch (_) {
    // 系统没有可用的分享目标时，退回写文件。
    final name = filename ?? 'share.txt';
    return shareTextFile(name, text);
  }
}

Future<void> _offerShare(File file, String filename) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/plain')],
        subject: filename,
        text: '开物实验室 · 分享',
        downloadFallbackEnabled: true,
      ),
    );
  } catch (_) {
    // 系统没有可用的分享目标时忽略，文件已经落盘了。
  }
}

Future<Directory> _exportDir() async {
  try {
    final external = await getExternalStorageDirectory();
    if (external != null) return external;
  } catch (_) {
    // 部分设备没有外部存储目录，回退到应用私有目录。
  }
  return getApplicationDocumentsDirectory();
}

bool get isSupported => true;
