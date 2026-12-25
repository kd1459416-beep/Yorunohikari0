import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yorunohikari/core/theme/app_palette.dart';
import 'package:yorunohikari/features/auth/login_screen.dart';

Widget _wrap(Widget child) =>
    MaterialApp(theme: ThemeData(extensions: [AppPalette.dark()]), home: child);

void main() {
  testWidgets('ログイン画面に主要な要素が表示される', (tester) async {
    await tester.pumpWidget(_wrap(const LoginScreen()));

    expect(find.text('ヨルノヒカリ'), findsOneWidget);
    expect(find.text('ログイン'), findsWidgets);
    expect(find.text('Googleでログイン'), findsOneWidget);
    expect(find.text('登録せずに試す'), findsOneWidget);
  });

  testWidgets('新規登録に切り替えるとボタンの表示が変わる', (tester) async {
    await tester.pumpWidget(_wrap(const LoginScreen()));

    await tester.tap(find.text('新規登録'));
    await tester.pump();

    expect(find.text('登録する'), findsOneWidget);
  });
}
