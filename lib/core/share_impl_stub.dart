/// 不支持文件分享的平台（如某些测试环境）的兜底实现。
Future<String> shareTextFile(String filename, String content) =>
    throw UnsupportedError('当前平台不支持分享文件');

Future<String> shareText(String text, {String? filename}) =>
    throw UnsupportedError('当前平台不支持分享');

bool get isSupported => false;
