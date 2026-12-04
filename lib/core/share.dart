import 'share_impl_stub.dart'
    if (dart.library.io) 'share_impl_native.dart'
    if (dart.library.js_interop) 'share_impl_web.dart' as impl;

/// 本地分享。
///
/// 原版可以把实验与截图分享到社交平台；本产品不联网、不上传任何数据，
/// 分享只发生在设备内部：
///
/// - 原生端：写入应用外部目录并调起系统分享面板，由用户自己决定发给谁
/// - Web 端：触发浏览器下载
/// - 其他环境：退化为复制到剪贴板
class Share {
  const Share._();

  /// 把 [content] 以 [filename] 为文件名分享出去。
  ///
  /// 返回便于展示给用户的位置描述；失败时抛出异常。
  static Future<String> shareTextFile(String filename, String content) =>
      impl.shareTextFile(filename, content);

  /// 把一段纯文本分享出去（用于「分享实验摘要」这类场景）。
  static Future<String> shareText(String text, {String? filename}) =>
      impl.shareText(text, filename: filename);

  /// 当前平台是否支持文件分享。
  static bool get isSupported => impl.isSupported;
}
