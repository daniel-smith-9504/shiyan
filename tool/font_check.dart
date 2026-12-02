import 'dart:io';

/// 字体字形探针：检查候选字符是否在内置字体中有字形。
///
/// 用法：dart run tool/font_check.dart "候选字符集合"
void main(List<String> args) {
  final candidates = args.isEmpty
      ? '℃°×÷√ρΩμλΔθαβγπ∑≈≤≥→↑↓·—₀₁₂₃₄₅₆₇₈₉⁰¹²³⁴⁵⁶⁷⁸⁹'
      : args.first;

  final data = File('assets/fonts/KaiwuSans.ttf').readAsBytesSync();
  int u16(int o) => (data[o] << 8) | data[o + 1];
  int u32b(int o) =>
      (data[o] << 24) | (data[o + 1] << 16) | (data[o + 2] << 8) | data[o + 3];

  var base = 0;
  if (data.length > 4 && data[0] == 0x74 && data[1] == 0x74 && data[2] == 0x63) {
    base = u32b(12);
  }
  final numTables = u16(base + 4);
  var cmapOffset = -1;
  for (var i = 0; i < numTables; i++) {
    final rec = base + 12 + i * 16;
    final tag = String.fromCharCodes(data.sublist(rec, rec + 4));
    if (tag == 'cmap') cmapOffset = u32b(rec + 8);
  }
  if (cmapOffset < 0) {
    stdout.writeln('未找到 cmap 表');
    return;
  }
  final numTablesCmap = u16(cmapOffset + 2);
  final covered = <int>{};
  for (var i = 0; i < numTablesCmap; i++) {
    final rec = cmapOffset + 4 + i * 8;
    final offset = u32b(rec + 4);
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
          covered.add(c);
        }
      }
    } else if (format == 12) {
      final nGroups = u32b(sub + 12);
      for (var g = 0; g < nGroups; g++) {
        final rec2 = sub + 16 + g * 12;
        final start = u32b(rec2);
        final end = u32b(rec2 + 4);
        for (var c = start; c <= end && c - start < 0x10000; c++) {
          covered.add(c);
        }
      }
    }
  }

  final missing = <String>[];
  for (final ch in candidates.runes) {
    if (ch < 128) continue;
    if (!covered.contains(ch)) {
      missing.add('${String.fromCharCode(ch)}(U+${ch.toRadixString(16).toUpperCase()})');
    }
  }
  if (missing.isEmpty) {
    stdout.writeln('全部字符都有字形');
  } else {
    stdout.writeln('缺少字形：${missing.join("、")}');
  }
}
