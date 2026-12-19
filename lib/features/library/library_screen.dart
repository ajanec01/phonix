import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/semantic_button.dart';
import '../../theme/app_colors.dart';
import '../learn/view/screens/credits_screen.dart';

/// The Library tab.
///
/// Still a stub for its own content; what it carries today is the way into
/// [CreditsScreen], which `CLAUDE.md` → Audio licensing requires to be
/// reachable from inside the app before any Creative Commons Attribution clip
/// ships.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldColor = isDark
        ? AppColors.surfaceContainerLowDark
        : AppColors.surfaceContainerLow;

    return Scaffold(
      backgroundColor: scaffoldColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            backgroundColor: scaffoldColor,
            surfaceTintColor: Colors.transparent,
            title: const Text('Library'),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 40),
              child: _CreditsEntry(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The row that opens [CreditsScreen].
///
/// A [SemanticButton] rather than a bare `GestureDetector`, so it is
/// announced as a button, activates on Space/Enter, and shows a focus outline
/// under keyboard or switch control.
class _CreditsEntry extends StatelessWidget {
  const _CreditsEntry();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark
        ? AppColors.surfaceContainerLowestDark
        : AppColors.surfaceContainerLowest;
    final borderColor = isDark
        ? AppColors.outlineVariantDark
        : AppColors.outlineVariant;
    final primaryTextColor = isDark
        ? AppColors.onSurfaceDark
        : AppColors.onSurface;
    final secondaryTextColor = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariant;

    return SemanticButton(
      semanticLabel: 'Audio credits',
      semanticHint:
          'Opens the list of sounds used in this app and who made '
          'them',
      borderRadius: BorderRadius.circular(14),
      onPressed: () => Navigator.of(
        context,
      ).push(CupertinoPageRoute<void>(builder: (_) => const CreditsScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Icon(
              CupertinoIcons.music_note_list,
              size: 22,
              color: primaryTextColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Audio credits',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: primaryTextColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'The sounds used in this app, and who made them',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: secondaryTextColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              CupertinoIcons.chevron_right,
              size: 14,
              color: secondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }
}
