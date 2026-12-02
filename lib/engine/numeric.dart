import 'dart:math' as math;

/// 数值工具
class Num {
  const Num._();

  /// 保留有效数字（去掉尾随 0）
  static String f(num v, {int digits = 2}) {
    if (v == 0) return '0';
    final s = v.toStringAsFixed(digits);
    if (!s.contains('.')) return s;
    var out = s;
    if (out.contains('.')) {
      out = out.replaceFirst(RegExp(r'0+$'), '');
      out = out.replaceFirst(RegExp(r'\.$'), '');
    }
    return out;
  }

  /// 科学计数法
  static String sci(num v, {int digits = 2}) {
    if (v == 0) return '0';
    final exp = (math.log(v.abs()) / math.ln10).floor();
    if (exp >= -2 && exp < 3) return f(v, digits: digits);
    final mant = v / math.pow(10, exp);
    return '${f(mant, digits: digits)}×10^$exp';
  }

  /// 有效数字计数
  static int sigFigs(num v) {
    if (v == 0) return 1;
    final s = v.abs().toString();
    if (s.contains('e')) {
      return s.split('e').first.replaceAll(RegExp(r'[^0-9]'), '').length;
    }
    final dot = s.indexOf('.');
    if (dot < 0) return s.length;
    final frac = s.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '');
    return s.substring(0, dot).length + (frac.isEmpty ? 0 : frac.length);
  }

  /// 四舍五入到指定有效数字
  static double roundSig(num v, int n) {
    if (v == 0) return 0;
    final exp = (math.log(v.abs()) / math.ln10).floor();
    final factor = math.pow(10, (n - 1 - exp)).toDouble();
    return (v * factor).round() / factor;
  }

  /// 线性拟合，返回 (斜率, 截距, 相关系数 r2)
  static (double, double, double) linearFit(List<(double, double)> pts) {
    if (pts.length < 2) return (0, 0, 0);
    final n = pts.length;
    var sx = 0.0, sy = 0.0, sxy = 0.0, sxx = 0.0, syy = 0.0;
    for (final p in pts) {
      sx += p.$1;
      sy += p.$2;
      sxy += p.$1 * p.$2;
      sxx += p.$1 * p.$1;
      syy += p.$2 * p.$2;
    }
    final denom = n * sxx - sx * sx;
    if (denom.abs() < 1e-12) return (0, sy / n, 0);
    final slope = (n * sxy - sx * sy) / denom;
    final intercept = (sy - slope * sx) / n;
    final ssTot = syy - sy * sy / n;
    final ssRes = syy - intercept * sy - slope * sxy;
    final r2 = ssTot.abs() < 1e-12 ? 1.0 : (1 - ssRes / ssTot).clamp(0.0, 1.0);
    return (slope, intercept, r2);
  }

  /// 最小二乘拟合（多元一次）
  static List<double> multiFit(List<List<double>> x, List<double> y) {
    final p = x.first.length;
    if (x.isEmpty || x.length < p + 1) return List.filled(p, 0);
    final a = List.generate(p + 1, (_) => List.filled(p + 1, 0.0));
    final b = List.filled(p + 1, 0.0);
    for (var i = 0; i < p; i++) {
      for (var j = 0; j < p; j++) {
        for (final row in x) {
          a[i][j] += row[i] * row[j];
        }
      }
      for (var k = 0; k < x.length; k++) {
        b[i] += x[k][i] * y[k];
      }
    }
    // 高斯消元
    for (var i = 0; i < p; i++) {
      var pivot = i;
      for (var r = i + 1; r < p; r++) {
        if (a[r][i].abs() > a[pivot][i].abs()) pivot = r;
      }
      final t = a[i];
      a[i] = a[pivot];
      a[pivot] = t;
      final tb = b[i];
      b[i] = b[pivot];
      b[pivot] = tb;
      if (a[i][i].abs() < 1e-12) continue;
      for (var r = 0; r < p; r++) {
        if (r == i) continue;
        final factor = a[r][i] / a[i][i];
        for (var c = i; c < p; c++) {
          a[r][c] -= factor * a[i][c];
        }
        b[r] -= factor * b[i];
      }
    }
    return List.generate(p, (i) => a[i][i].abs() < 1e-12 ? 0.0 : b[i] / a[i][i]);
  }

  /// 归一化到 0~1
  static double norm(double v, double min, double max) {
    if ((max - min).abs() < 1e-12) return 0;
    return ((v - min) / (max - min)).clamp(0.0, 1.0);
  }

  /// 限制范围
  static double clamp(double v, double min, double max) =>
      v < min ? min : (v > max ? max : v);

  /// 随机数（带种子，保证实验可复现）
  static double rand(int seed, double min, double max) {
    final r = math.Random(seed);
    return min + r.nextDouble() * (max - min);
  }
}
