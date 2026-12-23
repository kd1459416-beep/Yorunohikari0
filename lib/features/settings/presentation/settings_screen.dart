import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/inset_section.dart';
import '../../../core/widgets/labeled_segmented.dart';
import '../data/account_deletion_service.dart';
import '../data/user_repository.dart';
import 'credits_screen.dart';
import 'profile_edit_screen.dart';
import 'region_screen.dart';
import 'support_section.dart';
import '../../reminder/reminder_ui.dart';

Future<void> _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => page));

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _users = UserRepository();
  final _accountDeletion = AccountDeletionService();
  late Future<Map<String, dynamic>> _profile = _users.load();
  bool _deletingAccount = false;

  Future<void> _openProfile() async {
    await _push(context, const ProfileEditScreen());
    // 戻ってきたら、保存した内容を読み直す
    if (mounted) {
      setState(() {
        _profile = _users.load(); // 代入だけ。値を返さない書き方にする
      });
    }
  }

  String? _summary(Map<String, dynamic>? d) {
    final name = (d?['babyName'] as String?)?.trim() ?? '';
    if (name.isEmpty) return null;
    return name.length > 10 ? '${name.substring(0, 10)}…' : name;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 8, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'マイページ',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                children: [
                  InsetSection(
                    children: [
                      FutureBuilder<Map<String, dynamic>>(
                        future: _profile,
                        builder: (_, snap) => InsetTile(
                          title: 'プロフィール',
                          value: _summary(snap.data),
                          onTap: _openProfile,
                        ),
                      ),
                      InsetTile(
                        title: '地域',
                        onTap: () => _push(context, const RegionScreen()),
                      ),
                    ],
                  ),
                  const InsetSection(
                    header: '外観',
                    children: [AppearanceTile(), ToneTile()],
                  ),
                  const InsetSection(
                    header: '通知',
                    children: [ReminderSettingsTile()],
                  ),
                  const SupportSection(),
                  InsetSection(
                    children: [
                      InsetTile(
                        title: 'クレジット表記',
                        onTap: () => _push(context, const CreditsScreen()),
                      ),
                    ],
                  ),
                  InsetSection(
                    children: [
                      InsetTile(
                        title: 'ログアウト',
                        destructive: true,
                        onTap: FirebaseAuth.instance.signOut,
                      ),
                      InsetTile(
                        title: 'アカウントを削除',
                        destructive: true,
                        trailing: _deletingAccount
                            ? const CupertinoActivityIndicator()
                            : null,
                        onTap: _deletingAccount
                            ? null
                            : () => _deleteAccount(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await confirmDialog(
      context,
      message:
          'アカウントを削除すると、プロフィール・育児記録・AI対話の履歴・広場への投稿が'
          'すべて削除され、元に戻せません。本当に削除しますか？',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    setState(() => _deletingAccount = true);
    try {
      await _runDeletion(context);
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  Future<void> _runDeletion(BuildContext context) async {
    try {
      await _accountDeletion.deleteAccount();
      // 成功するとAuthGateがサインアウト状態を検知して、自動でログイン画面に切り替わる
    } on ReauthenticationRequiredException catch (e) {
      if (!context.mounted) return;
      final reauthenticated = await _reauthenticate(context, e.providerId);
      if (reauthenticated && context.mounted) {
        await _accountDeletion.deleteAccount();
      }
    } catch (e) {
      debugPrint('アカウント削除エラー: $e');
      if (context.mounted) {
        await _notice(context, '削除できませんでした。電波の良い場所でもう一度お試しください。');
      }
    }
  }

  Future<bool> _reauthenticate(BuildContext context, String providerId) async {
    try {
      if (providerId == 'google.com') {
        await _accountDeletion.reauthenticateWithGoogle();
        return true;
      }
      if (providerId == 'password') {
        final password = await _askPassword(context);
        if (password == null || password.isEmpty) return false;
        await _accountDeletion.reauthenticateWithPassword(password);
        return true;
      }
      if (context.mounted) {
        await _notice(context, 'セキュリティのため、一度ログアウトしてから再度ログインし、もう一度お試しください。');
      }
      return false;
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled && context.mounted) {
        await _notice(context, 'Googleへの再ログインに失敗しました。');
      }
      return false;
    } catch (e) {
      debugPrint('再ログインエラー: $e');
      if (context.mounted) await _notice(context, '再ログインできませんでした。');
      return false;
    }
  }

  Future<String?> _askPassword(BuildContext context) {
    final controller = TextEditingController();
    return showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('パスワードの確認'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            placeholder: 'パスワード',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('キャンセル'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('確認'),
          ),
        ],
      ),
    );
  }

  Future<void> _notice(BuildContext context, String message) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        content: Padding(padding: const EdgeInsets.only(top: 8), child: Text(message)),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }
}

/// [ ライト | ダーク ] の2択
class AppearanceTile extends StatelessWidget {
  const AppearanceTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LabeledSegmented<ThemeMode>(
        value: theme.mode,
        options: const {ThemeMode.light: 'ライト', ThemeMode.dark: 'ダーク'},
        onChanged: theme.setMode,
      ),
    );
  }
}

/// 選んでいるモードの色味を調整する
///  ライト: やわらかい白 ←→ クリーム
///  ダーク: 青み ←→ 漆黒
class ToneTile extends StatelessWidget {
  const ToneTile({super.key});

  /// CupertinoSlider の左右の余白に合わせて、ラベルをトラックの端に揃える
  static const _trackInset = 8.0;

  /// ライト/ダーク切替のフェード時間
  static const _fade = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final theme = ThemeScope.of(context);
    final p = AppPalette.of(context);
    final isLight = theme.mode == ThemeMode.light;
    final caption = TextStyle(fontSize: 12, color: p.textSecondary);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: AnimatedSwitcher(
        duration: _fade,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, ?current],
        ),
        child: Column(
          key: ValueKey(isLight), // モードが変わったときだけ入れ替わる
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isLight ? '色味' : '暗さ',
              style: TextStyle(fontSize: 16, color: p.textPrimary),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity, // カード幅いっぱいに伸ばす
              child: CupertinoSlider(
                value: isLight ? theme.warmth : theme.depth,
                activeColor: p.accent,
                onChangeStart: (_) => theme.beginTuning(), // 触れた瞬間: アニメーションを止める
                onChanged: isLight
                    ? theme.setWarmth
                    : theme.setDepth, // 指に即座に追従
                onChangeEnd: (_) => theme.endTuning(), // 離したら保存
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _trackInset),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isLight ? 'やわらかい白' : '青み', style: caption),
                  Text(isLight ? 'クリーム' : '漆黒', style: caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
