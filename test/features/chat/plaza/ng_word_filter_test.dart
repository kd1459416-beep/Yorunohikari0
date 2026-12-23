import 'package:flutter_test/flutter_test.dart';
import 'package:yorunohikari/features/chat/plaza/ng_word_filter.dart';

void main() {
  group('containsNgContent', () {
    test('ふつうの投稿は弾かない', () {
      expect(containsNgContent('今日は夜泣きがひどくて大変でした'), isFalse);
    });

    test('暴言を含む投稿は弾く', () {
      expect(containsNgContent('クソ親って言われた気がする'), isTrue);
    });

    test('電話番号らしき並びを含む投稿は弾く', () {
      expect(containsNgContent('連絡先は090-1234-5678です'), isTrue);
      expect(containsNgContent('09012345678に電話して'), isTrue);
    });

    test('LINEやInstagramへの誘導は弾く', () {
      expect(containsNgContent('ラインIDを交換しませんか'), isTrue);
      expect(containsNgContent('インスタやってます'), isTrue);
      expect(containsNgContent('instagramのIDは@example123です'), isTrue);
    });

    test('大文字・小文字の違いでもすり抜けない', () {
      expect(containsNgContent('LINE IDを交換しよう'), isTrue);
    });
  });
}
