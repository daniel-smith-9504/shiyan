import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// 原生端实现：写文件到应用外部目录，并可调起系统分享面板。
Future<String> saveTextFile(String filename, String content) async {
  final dir = await _exportDir();
  final file = File('${dir.path}${Platform.pathSeparator}$filename');
  await file.writeAsString(content, flush: true);
  await _offerShare(file, filename);
  return file.path;
}

/// 分享是锦上添花，分享面板被取消或不可用时不能影响导出本身。
Future<void> _offerShare(File file, String filename) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: filename,
        text: '开物实验室 · 学习记录备份',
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

Future<String?> pickTextFile() async {
  const group = XTypeGroup(
    label: '开物实验室学习记录',
    extensions: ['json'],
  );
  final file = await openFile(acceptedTypeGroups: [group]);
  if (file == null) return null;
  return file.readAsString();
}

bool get isSupported => true;
