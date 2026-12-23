import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'bgm_controller.dart';
import 'bgm_icon.dart';
import 'sound_data.dart';

/// BGM画面の下に表示する、すりガラス風のミニプレイヤー（Apple Music風）。
/// 他のタブの操作を邪魔しないよう、この画面の中だけに表示する。
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key, required this.controller, this.onTap});

  final BgmController controller;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final song = controller.current;
        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: song == null
              ? const SizedBox(width: double.infinity) // 高さ0 = 非表示
              : _FloatingPlayer(
                  song: song,
                  isPlaying: controller.isPlaying,
                  onTogglePlay: controller.togglePlayPause,
                  onTap: onTap,
                ),
        );
      },
    );
  }
}

class _FloatingPlayer extends StatelessWidget {
  const _FloatingPlayer({
    required this.song,
    required this.isPlaying,
    required this.onTogglePlay,
    this.onTap,
  });

  final SoundItem song;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final kind = BgmIconKind.of(song.category);
    final color = kind.color(dark);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.45),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    child: Center(child: BgmIcon(kind: kind, dark: true, size: 22)),
                  ),
                  const SizedBox(width: 12),
                  // 曲名とカテゴリ。長い曲名は省略記号で切る
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          song.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ControlButton(
                    icon: isPlaying
                        ? CupertinoIcons.pause_fill
                        : CupertinoIcons.play_fill,
                    onTap: onTogglePlay,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 押しやすい円形の再生/一時停止ボタン
class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.18),
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }
}
