import 'package:flutter/material.dart';
import 'ai_chat_sheet.dart';

/// AIボタンの色。ライト/ダークどちらでも同じ、明るめの紫にする
/// （テーマのglow色は健診カテゴリなどにも使うため、ここは独立させている）
const _aiButtonColor = Color(0xFFA78BFA);

/// メインコンテンツの右下に常に浮かぶ、AI対話を開くための独立したボタン。
/// 広場のタイムラインなど、メイン画面の操作は一切変更せず、その上に重ねて置く。
class AiAssistantButton extends StatelessWidget {
  const AiAssistantButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AiChatSheet.show(context),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: _aiButtonColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.smart_toy_rounded, color: Colors.black87, size: 22),
            SizedBox(height: 2),
            Text(
              'AI対話',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
