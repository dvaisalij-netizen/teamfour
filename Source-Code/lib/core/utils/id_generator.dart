import 'dart:math';

class IdGenerator {
  IdGenerator._();

  static final Random _random = Random();

  static String next([String prefix = 'id']) {
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rand = _random.nextInt(0xFFFFFF).toRadixString(36).padLeft(5, '0');
    return '${prefix}_${ts}_$rand';
  }
}
