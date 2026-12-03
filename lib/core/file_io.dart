import 'file_io_impl_stub.dart'
    if (dart.library.io) 'file_io_impl_native.dart'
    if (dart.library.js_interop) 'file_io_impl_web.dart' as impl;

/// 文件读写能力。
///
/// 开物实验室完全本地运行，不连任何服务器。导出学习记录时把数据写成
/// 一个 JSON 文件交给用户自己保管；导入时再从用户选中的文件读回来。
///
/// - 原生端（Android）：写入应用外部目录，并可调起系统分享面板
/// - Web 端：触发浏览器下载，导入时用文件选择框
/// - 其他环境：退化为不支持
class FileIo {
  const FileIo._();

  /// 把 [content] 保存为名为 [filename] 的文本文件。
  ///
  /// 返回一个便于展示给用户的位置描述（原生端是文件路径，Web 端是文件名）。
  /// 失败时抛出异常。
  static Future<String> saveTextFile(String filename, String content) =>
      impl.saveTextFile(filename, content);

  /// 让用户挑一个文本文件并读回内容；用户取消选择时返回 `null`。
  static Future<String?> pickTextFile() => impl.pickTextFile();

  /// 当前平台是否支持导出/导入。
  static bool get isSupported => impl.isSupported;
}
