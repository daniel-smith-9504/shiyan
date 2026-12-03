import 'package:flutter_test/flutter_test.dart';
import 'package:kaiwu_lab/content/catalog.dart';
import 'package:kaiwu_lab/domain/sim_base.dart';

/// 步骤完成条件的读数键健全性检查。
///
/// 每个实验的每一步都有一条完成条件。完成条件通过 `SimSnapshot` 读取读数，
/// 如果它引用的键在模型快照里根本不存在，这一步就永远无法完成，
/// 学生会被卡在这里。
///
/// 本测试用一个「会记录读取行为的」快照调用完成条件，
/// 收集它读到的全部键，再与模型实际提供的键做交叉核对。
///
/// 注：具体的操作序列可达性由 `step_reachability_test.dart` 的
/// 人工脚本保证；本测试负责兜住「引用了不存在的键」这一类硬错误。
void main() {
  group('实验必须绑定仿真装置', () {
    for (final exp in Catalog.experiments) {
      test('${exp.id} 绑定了装置', () {
        expect(exp.modelFactory, isNotNull, reason: '${exp.id} 缺少仿真装置');
        expect(exp.modelFactory!(), isNotNull);
      });
    }
  });

  group('步骤完成条件引用的读数键必须存在', () {
    for (final exp in Catalog.experiments) {
      test('${exp.id} 的每一步都引用了模型提供的读数键', () {
        final model = exp.modelFactory!() as SimModel;
        final snapshot = model.snapshot;

        for (var i = 0; i < exp.steps.length; i++) {
          final step = exp.steps[i];
          final done = step.done;
          if (done == null) continue;

          final reads = _ReadingTracker();
          try {
            done(SimSnapshot(numbers: reads.numbers, texts: reads.texts));
          } catch (_) {
            // 探针对未知操作可能抛异常，忽略
          }

          final missing = <String>[];
          for (final key in reads.numericKeys) {
            if (!snapshot.numbers.containsKey(key)) missing.add(key);
          }
          for (final key in reads.textKeys) {
            if (!snapshot.texts.containsKey(key)) missing.add(key);
          }

          expect(missing, isEmpty,
              reason: '${exp.id} 第 ${i + 1} 步「${step.title}」引用了模型快照中不存在的读数键：'
                  '${missing.join("、")}');
        }
      });
    }
  });
}

/// 记录完成条件读取了哪些键
class _ReadingTracker {
  final numericKeys = <String>{};
  final textKeys = <String>{};

  late final Map<String, double> numbers = _LogMap<String, double>(numericKeys);
  late final Map<String, String> texts = _LogMap<String, String>(textKeys);
}

/// 记录每次读取的键
class _LogMap<K, V> implements Map<K, V> {
  _LogMap(this.log);

  final Set<String> log;
  final Map<K, V> _inner = <K, V>{};

  @override
  V? operator [](Object? key) {
    if (key is String) log.add(key);
    return _inner[key as K?];
  }

  @override
  bool containsKey(Object? key) {
    if (key is String) log.add(key);
    return _inner.containsKey(key);
  }

  @override
  void operator []=(K key, V value) => _inner[key] = value;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      _inner.noSuchMethod(invocation);
}
