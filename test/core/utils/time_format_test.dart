import 'package:flutter_test/flutter_test.dart';
import 'package:yorunohikari/core/utils/time_format.dart';

void main() {
  group('formatSpan', () {
    test('時間と分の両方があるとき', () {
      expect(formatSpan(const Duration(hours: 1, minutes: 12)), '1時間12分');
    });

    test('時間だけのとき', () {
      expect(formatSpan(const Duration(hours: 2)), '2時間');
    });

    test('分だけのとき', () {
      expect(formatSpan(const Duration(minutes: 45)), '45分');
    });
  });

  group('formatCountdown', () {
    test('1時間未満は mm:ss', () {
      expect(formatCountdown(const Duration(minutes: 12, seconds: 34)), '12:34');
    });

    test('1時間以上は h:mm:ss', () {
      expect(
        formatCountdown(const Duration(hours: 1, minutes: 5, seconds: 9)),
        '1:05:09',
      );
    });
  });

  group('ElapsedTime', () {
    final now = DateTime(2026, 1, 1, 12, 0);

    test('1分未満は「たった今」', () {
      final t = ElapsedTime.since(now.subtract(const Duration(seconds: 30)), now: now);
      expect(t.isJustNow, isTrue);
      expect(t.text, 'たった今');
    });

    test('45分前', () {
      final t = ElapsedTime.since(now.subtract(const Duration(minutes: 45)), now: now);
      expect(t.text, '45分前');
    });

    test('2時間38分前', () {
      final t = ElapsedTime.since(
        now.subtract(const Duration(hours: 2, minutes: 38)),
        now: now,
      );
      expect(t.text, '2時間38分前');
    });

    test('ちょうど2時間前は分を省く', () {
      final t = ElapsedTime.since(now.subtract(const Duration(hours: 2)), now: now);
      expect(t.text, '2時間前');
    });

    test('日をまたぐと分は省く', () {
      final t = ElapsedTime.since(
        now.subtract(const Duration(days: 1, hours: 5, minutes: 20)),
        now: now,
      );
      expect(t.text, '1日5時間前');
    });

    test('端末の時計がずれて未来時刻になっても0分扱いにする', () {
      final t = ElapsedTime.since(now.add(const Duration(minutes: 5)), now: now);
      expect(t.isJustNow, isTrue);
      expect(t.duration, Duration.zero);
    });
  });
}
