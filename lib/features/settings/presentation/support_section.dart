import 'package:flutter/cupertino.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_links.dart';
import '../../../core/widgets/inset_section.dart';
import 'legal_document_screen.dart';
import 'news_screen.dart';

class SupportSection extends StatelessWidget {
  const SupportSection({super.key});

  @override
  Widget build(BuildContext context) {
    return InsetSection(
      header: 'サポート',
      children: [
        InsetTile(
          title: 'お知らせ',
          onTap: () => Navigator.of(
            context,
          ).push(CupertinoPageRoute<void>(builder: (_) => const NewsScreen())),
        ),
        InsetTile(title: 'お問い合わせ', onTap: () => _contact(context)),
        InsetTile(title: 'アプリをレビューする', onTap: () => _review(context)),
        InsetTile(title: 'アプリを共有する', onTap: _share),
        InsetTile(
          title: '利用規約',
          onTap: () => _openLegalDocument(
            context,
            title: '利用規約',
            assetPath: 'legal/terms_of_service.md',
          ),
        ),
        InsetTile(
          title: 'プライバシーポリシー',
          onTap: () => _openLegalDocument(
            context,
            title: 'プライバシーポリシー',
            assetPath: 'legal/privacy_policy.md',
          ),
        ),
      ],
    );
  }
}

Future<bool> _open(
  Uri uri, {
  LaunchMode mode = LaunchMode.externalApplication,
}) async {
  try {
    return await launchUrl(uri, mode: mode);
  } catch (e) {
    debugPrint('起動エラー: $e');
    return false;
  }
}

Future<void> _notice(
  BuildContext context,
  String message, {
  List<Widget> extra = const [],
}) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(message),
      ),
      actions: [
        ...extra,
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('閉じる'),
        ),
      ],
    ),
  );
}

Future<void> _contact(BuildContext context) async {
  if (AppLinks.contactFormUrl.isEmpty) {
    await _notice(context, 'お問い合わせフォームが未設定です。');
    return;
  }
  final uri = Uri.parse(AppLinks.contactFormUrl);
  if (await _open(uri) || !context.mounted) return;
  await _notice(context, 'お問い合わせフォームを開けませんでした。');
}

Future<void> _review(BuildContext context) async {
  final uri = AppLinks.reviewUri;
  if (uri == null) {
    await _notice(context, 'レビューのページは、アプリの公開後に開けるようになります。');
    return;
  }
  await _open(uri);
}

Future<void> _share() => SharePlus.instance.share(
  ShareParams(text: AppLinks.shareText, subject: 'ヨルノヒカリ'),
);

void _openLegalDocument(
  BuildContext context, {
  required String title,
  required String assetPath,
}) {
  Navigator.of(context).push(
    CupertinoPageRoute<void>(
      builder: (_) => LegalDocumentScreen(title: title, assetPath: assetPath),
    ),
  );
}
