import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import 'ai_chat_view.dart';

/// 下からせり上がるAI対話専用シート。
/// 片手操作でも「開く（ボタンをタップ）・閉じる（下にスワイプ）」が
/// どちらも親指の届く範囲で完結するようにしている。
class AiChatSheet extends StatelessWidget {
  const AiChatSheet({super.key});

  static Future<void> show(BuildContext context) {
    final p = AppPalette.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: p.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const AiChatSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Padding(
      // キーボード表示中も、入力欄がキーボードの上に残るようにする
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: Column(
          children: [
            Text(
              'AI対話',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Expanded(child: AiChatView()),
          ],
        ),
      ),
    );
  }
}
