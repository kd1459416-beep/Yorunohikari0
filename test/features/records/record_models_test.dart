import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yorunohikari/features/records/record_models.dart';

CareRecord _record({
  required RecordType type,
  required DateTime endedAt,
  Duration duration = Duration.zero,
  String detail = '',
  double? value,
}) => CareRecord(
  type: type,
  endedAt: endedAt,
  duration: duration,
  detail: detail,
  value: value,
);

void main() {
  group('CareRecord.amountMl', () {
    test('詳細文字列から ml を取り出す', () {
      final r = _record(
        type: RecordType.nursing,
        endedAt: DateTime(2026, 1, 1),
        detail: 'ミルク (80ml) • 完飲',
      );
      expect(r.amountMl, 80);
    });

    test('ml の記載がなければ 0', () {
      final r = _record(
        type: RecordType.nursing,
        endedAt: DateTime(2026, 1, 1),
        detail: '母乳 (左右5分ずつ)',
      );
      expect(r.amountMl, 0);
    });
  });

  group('授乳の種類の判定', () {
    test('ミルクはミルク、母乳ではない', () {
      final r = _record(
        type: RecordType.nursing,
        endedAt: DateTime(2026, 1, 1),
        detail: 'ミルク (80ml)',
      );
      expect(r.isMilk, isTrue);
      expect(r.isBreast, isFalse);
      expect(r.countsAsBreastfeeding, isFalse);
    });

    test('母乳は母乳としてカウントされる', () {
      final r = _record(
        type: RecordType.nursing,
        endedAt: DateTime(2026, 1, 1),
        detail: '母乳 (左右5分ずつ)',
      );
      expect(r.isMilk, isFalse);
      expect(r.isBreast, isTrue);
      expect(r.countsAsBreastfeeding, isTrue);
    });

    test('混合はミルクの見た目だが母乳としてもカウントされる', () {
      final r = _record(
        type: RecordType.nursing,
        endedAt: DateTime(2026, 1, 1),
        detail: '混合 (40ml)',
      );
      expect(r.isMilk, isTrue);
      expect(r.isBreast, isFalse);
      expect(r.countsAsBreastfeeding, isTrue);
    });
  });

  group('startedAt', () {
    test('終了時刻から所要時間を引いた時刻になる', () {
      final r = _record(
        type: RecordType.sleep,
        endedAt: DateTime(2026, 1, 1, 21, 30),
        duration: const Duration(minutes: 20),
      );
      expect(r.startedAt, DateTime(2026, 1, 1, 21, 10));
    });
  });

  group('CareRecord.fromMap / toMap', () {
    test('toMap したものを fromMap で読み戻すと同じ内容になる', () {
      final original = CareRecord(
        type: RecordType.poop,
        endedAt: DateTime(2026, 3, 4, 9, 15),
        duration: const Duration(minutes: 2, seconds: 30),
        detail: '硬さ ふつう / 量 多め',
        attributes: const {'硬さ': 'ふつう', '量': '多め'},
        note: '緑っぽい',
      );

      final restored = CareRecord.fromMap(original.toMap(), id: 'abc');

      expect(restored, isNotNull);
      expect(restored!.id, 'abc');
      expect(restored.type, RecordType.poop);
      expect(restored.endedAt, original.endedAt);
      expect(restored.duration, original.duration);
      expect(restored.detail, original.detail);
      expect(restored.attributes, original.attributes);
      expect(restored.note, original.note);
    });

    test('種別が不明なら null を返す', () {
      final result = CareRecord.fromMap({
        'type': '不明な種別',
        'timestamp': Timestamp.fromDate(DateTime(2026, 1, 1)),
      });
      expect(result, isNull);
    });

    test('timestamp がなければ null を返す', () {
      final result = CareRecord.fromMap({'type': '授乳'});
      expect(result, isNull);
    });
  });

  group('RecordAggregation', () {
    test('hourlyTotals は開始時刻の時間ごとに合計する', () {
      final records = [
        _record(
          type: RecordType.pee,
          endedAt: DateTime(2026, 1, 1, 3, 10),
        ),
        _record(
          type: RecordType.pee,
          endedAt: DateTime(2026, 1, 1, 3, 40),
        ),
        _record(
          type: RecordType.pee,
          endedAt: DateTime(2026, 1, 1, 14, 0),
        ),
      ];

      final totals = records.hourlyTotals((r) => RecordType.pee.valueOf(r));

      expect(totals.length, 24);
      expect(totals[3], 2);
      expect(totals[14], 1);
      expect(totals[0], 0);
    });

    test('dailyTotals は直近 N 日ぶんを古い日から並べる', () {
      final today = DateTime.utc(2026, 1, 10);
      final records = [
        _record(type: RecordType.pee, endedAt: DateTime.utc(2026, 1, 10)), // 今日
        _record(type: RecordType.pee, endedAt: DateTime.utc(2026, 1, 9)), // 昨日
        _record(type: RecordType.pee, endedAt: DateTime.utc(2026, 1, 9)), // 昨日もう1件
        _record(type: RecordType.pee, endedAt: DateTime.utc(2025, 12, 1)), // 範囲外
      ];

      final totals = records.dailyTotals(
        (r) => RecordType.pee.valueOf(r),
        today: today,
        days: 3,
      );

      // [8日, 9日, 10日]
      expect(totals, [0, 2, 1]);
    });
  });

  group('categoryStats', () {
    test('授乳・ミルクカテゴリは母乳回数とミルク量を集計する', () {
      final records = [
        _record(
          type: RecordType.nursing,
          endedAt: DateTime(2026, 1, 1, 1, 0),
          detail: '母乳 (左右5分ずつ)',
        ),
        _record(
          type: RecordType.nursing,
          endedAt: DateTime(2026, 1, 1, 4, 0),
          detail: 'ミルク (80ml)',
        ),
        _record(
          type: RecordType.nursing,
          endedAt: DateTime(2026, 1, 1, 7, 0),
          detail: '混合 (40ml)',
        ),
      ];

      final stats = categoryStats(RecordCategory.feeding, records);

      expect(stats[0].label, '母乳');
      expect(stats[0].value, '2回'); // 母乳 + 混合
      expect(stats[1].label, 'ミルク');
      expect(stats[1].value, '120ml'); // 80 + 40
    });

    test('体調・ケアカテゴリは最高体温を出す', () {
      final records = [
        _record(
          type: RecordType.temperature,
          endedAt: DateTime(2026, 1, 1, 6, 0),
          value: 36.8,
        ),
        _record(
          type: RecordType.temperature,
          endedAt: DateTime(2026, 1, 1, 18, 0),
          value: 37.5,
        ),
      ];

      final stats = categoryStats(RecordCategory.care, records);
      expect(stats.first.label, '体温（最高）');
      expect(stats.first.value, '37.5℃');
    });

    test('体温の記録がなければ「—」を出す', () {
      final stats = categoryStats(RecordCategory.care, const []);
      expect(stats.first.value, '—');
    });
  });

  group('NumberField', () {
    const field = NumberField(
      label: '体温',
      unit: '℃',
      min: 35.0,
      max: 42.0,
      step: 0.1,
      initial: 36.5,
      decimals: 1,
    );

    test('インデックスから値、値からインデックスへ変換できる', () {
      expect(field.valueAt(0), 35.0);
      expect(field.valueAt(15), 36.5);
      expect(field.indexOf(36.5), 15);
    });

    test('範囲外の値は端にまるめる', () {
      expect(field.indexOf(100), field.count - 1);
      expect(field.indexOf(-10), 0);
    });
  });
}
