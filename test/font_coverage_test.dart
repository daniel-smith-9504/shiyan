import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 字体覆盖检查：应用里出现的每一个非 ASCII 字符都必须在内置字体中有字形，
/// 否则界面上会显示成空白（渲染时不易察觉）。
void main() {
  test('内置字体覆盖应用用到的所有字符', () {
    final font = File('assets/fonts/KaiwuSans.ttf');
    expect(font.existsSync(), isTrue, reason: '缺少字体文件');

    final bytes = font.readAsBytesSync();
    final cmap = _parseCmap(bytes);
    expect(cmap.isNotEmpty, isTrue, reason: '无法解析字体 cmap');

    final used = <String, int>{};
    for (final entry in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!entry.path.endsWith('.dart')) continue;
      final code = _stripComments(entry.readAsStringSync());
      for (final rune in code.runes) {
        if (rune > 127) {
          used[String.fromCharCode(rune)] = (used[String.fromCharCode(rune)] ?? 0) + 1;
        }
      }
    }

    expect(used.length, greaterThan(100), reason: '未扫描到中文字符');

    final missing = used.keys.where((ch) => !cmap.contains(ch.codeUnitAt(0))).toList()
      ..sort();
    expect(
      missing,
      isEmpty,
      reason: '字体缺少以下字形，界面上会显示为空白：'
          '${missing.map((c) => '$c(U+${c.codeUnitAt(0).toRadixString(16).toUpperCase()})').join('、')}',
    );
  });
}

/// 去掉注释，避免注释里的字符被误判为界面文案
String _stripComments(String source) {
  final out = StringBuffer();
  for (final line in source.split('\n')) {
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('//')) continue;
    final idx = line.indexOf('//');
    out.writeln(idx >= 0 ? line.substring(0, idx) : line);
  }
  return out.toString();
}

/// 从 TrueType/TTC 中提取 Unicode → glyph id 映射
Set<int> _parseCmap(List<int> bytes) {
  final data = File('assets/fonts/KaiwuSans.ttf').readAsBytesSync();
  final result = <int>{};

  int u16(int o) => (data[o] << 8) | data[o + 1];
  int u32(int o) =>
      (data[o] << 24) | (data[o + 1] << 16) | (data[o + 2] << 8) | data[o + 3];

  // TTC 头
  var base = 0;
  if (bytes.length > 4 && data[0] == 0x74 && data[1] == 0x74 && data[2] == 0x63) {
    base = u32(12);
  }

  final numTables = u16(base + 4);
  var cmapOffset = -1;
  for (var i = 0; i < numTables; i++) {
    final rec = base + 12 + i * 16;
    final tag = String.fromCharCodes(data.sublist(rec, rec + 4));
    if (tag == 'cmap') cmapOffset = u32(rec + 8);
  }
  if (cmapOffset < 0) return result;

  final numTablesCmap = u16(cmapOffset + 2);
  for (var i = 0; i < numTablesCmap; i++) {
    final rec = cmapOffset + 4 + i * 8;
    final offset = u32(rec + 4);
    final sub = cmapOffset + offset;
    final format = u16(sub);
    if (format == 4) {
      final segX2 = u16(sub + 6);
      final segs = segX2 ~/ 2;
      final endBase = sub + 14;
      final startBase = endBase + segX2 + 2;
      for (var s = 0; s < segs; s++) {
        final end = u16(endBase + s * 2);
        final start = u16(startBase + s * 2);
        if (start == 0xFFFF) continue;
        for (var c = start; c <= end && c != 0x10000; c++) {
          result.add(c);
        }
      }
    } else if (format == 12) {
      final nGroups = u32(sub + 12);
      for (var g = 0; g < nGroups; g++) {
        final rec2 = sub + 16 + g * 12;
        final start = u32(rec2);
        final end = u32(rec2 + 4);
        for (var c = start; c <= end && c - start < 0x10000; c++) {
          result.add(c);
        }
      }
    }
  }
  return result;
}
