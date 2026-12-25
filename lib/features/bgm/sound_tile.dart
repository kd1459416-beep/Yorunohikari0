import 'package:flutter/material.dart';
import '../../core/theme/app_palette.dart';
import 'bgm_icon.dart';
import 'sound_data.dart';

/// 曲の1行。左にカテゴリのイラスト、右に再生状態のアイコン。
class SoundTile extends StatelessWidget {
  const SoundTile({
    super.key,
    required this.item,
    required this.isPlaying,
    required this.onTap,
  });

  final SoundItem item;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final kind = BgmIconKind.of(item.category);
    final color = kind.color(dark);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // アートワーク風の角丸スクエア。再生中は少し濃くなる
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: isPlaying ? 0.55 : 0.28),
                    color.withValues(alpha: isPlaying ? 0.28 : 0.12),
                  ],
                ),
              ),
              child: Center(child: BgmIcon(kind: kind, dark: dark, size: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isPlaying ? FontWeight.w700 : FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.graphic_eq_rounded,
                        size: 13,
                        color: isPlaying ? p.accent : p.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isPlaying ? p.accent : p.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPlaying ? p.accent : Colors.transparent,
              ),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 20,
                color: isPlaying ? Colors.black87 : p.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
