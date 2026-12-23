import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import 'ai_assistant_button.dart';
import 'plaza/plaza_view.dart';

/// 「チャット」タブ。投稿ベースの広場（ママ広場）をメインコンテンツとし、
/// AIとの対話は右下の独立したボタンから、別画面として開く。
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 8, 8, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'ママ広場',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                const PlazaView(),
                // 広場右下の「つぶやく」ボタンの上に重ならないよう、さらに上に配置
                const Positioned(
                  right: 20,
                  bottom: 86,
                  child: AiAssistantButton(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
