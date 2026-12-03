/// 不支持文件读写的平台（如某些测试环境）的兜底实现。
Future<String> saveTextFile(String filename, String content) =>
    throw UnsupportedError('当前平台不支持文件导出');

Future<String?> pickTextFile() async => null;

bool get isSupported => false;
