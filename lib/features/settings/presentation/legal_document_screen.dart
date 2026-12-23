import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../../core/theme/app_palette.dart';

/// `legal/` 配下のMarkdownファイル（利用規約・プライバシーポリシー）を、
/// 外部ページを開かずアプリ内でそのまま表示する画面。
/// 見出し・番号付きリスト・箇条書き・太字だけを解釈する簡易表示で、
/// このアプリの規約・ポリシー文書の書式には十分な範囲。
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.assetPath,
  });

  final String title;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(assetPath),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                '読み込めませんでした',
                style: TextStyle(color: AppPalette.of(context).textSecondary),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: _parseMarkdown(context, snapshot.data!),
          );
        },
      ),
    );
  }
}

List<Widget> _parseMarkdown(BuildContext context, String source) {
  final p = AppPalette.of(context);
  final body = TextStyle(fontSize: 15, height: 1.6, color: p.textPrimary);
  final widgets = <Widget>[];

  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    final trimmed = line.trim();

    if (trimmed.isEmpty) {
      widgets.add(const SizedBox(height: 10));
    } else if (trimmed == '---') {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Divider(color: p.hairline),
        ),
      );
    } else if (trimmed.startsWith('# ')) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            trimmed.substring(2),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
      );
    } else if (trimmed.startsWith('## ')) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(
            trimmed.substring(3),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
      );
    } else {
      final numbered = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(trimmed);
      final isBullet = trimmed.startsWith('- ');
      // 行頭の空白が多いほど、番号付き項目の説明の続きとして一段下げる
      final indentLevel = (line.length - line.trimLeft().length) >= 3 ? 1 : 0;

      if (numbered != null) {
        widgets.add(
          _listRow(
            marker: '${numbered.group(1)}. ',
            text: numbered.group(2)!,
            style: body,
          ),
        );
      } else if (isBullet) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: _listRow(marker: '• ', text: trimmed.substring(2), style: body),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(
              left: indentLevel == 1 ? 20 : 0,
              bottom: 4,
            ),
            child: Text.rich(TextSpan(children: _inlineSpans(trimmed, body))),
          ),
        );
      }
    }
  }
  return widgets;
}

Widget _listRow({required String marker, required String text, required TextStyle style}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(marker, style: style),
        Expanded(child: Text.rich(TextSpan(children: _inlineSpans(text, style)))),
      ],
    ),
  );
}

/// `**太字**` だけを解釈する、最小限のインライン装飾
List<InlineSpan> _inlineSpans(String text, TextStyle base) {
  final pattern = RegExp(r'\*\*(.+?)\*\*');
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start), style: base));
    spans.add(
      TextSpan(
        text: m.group(1),
        style: base.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last), style: base));
  return spans;
}
