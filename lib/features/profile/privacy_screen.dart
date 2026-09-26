import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';

/// Shows the privacy policy bundled at [assetPath] (also published on the web
/// at `/privacy`).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const assetPath = 'assets/legal/privacy_policy.md';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.privacyTitle)),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(assetPath),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SelectionArea(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: _render(context, snapshot.data!),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Renders the small Markdown subset the policy uses: `#`/`##` headings,
  /// `-` bullets and paragraphs.
  static List<Widget> _render(BuildContext context, String markdown) {
    final theme = Theme.of(context).textTheme;
    const body = TextStyle(color: AppColors.textSecondary, height: 1.45);
    final widgets = <Widget>[];
    for (final line in markdown.split('\n')) {
      final text = line.trimRight();
      if (text.isEmpty) continue;
      if (text.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.lg,
              bottom: AppSpacing.xs,
            ),
            child: Text(
              text.substring(3),
              style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        );
      } else if (text.startsWith('# ')) {
        widgets.add(
          Text(
            text.substring(2),
            style: theme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        );
      } else if (text.startsWith('- ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              bottom: AppSpacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('•  ', style: body),
                Expanded(child: Text(text.substring(2), style: body)),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(text, style: body),
          ),
        );
      }
    }
    return widgets;
  }
}
