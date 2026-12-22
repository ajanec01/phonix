import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/semantic_button.dart';
import '../../../../theme/app_colors.dart';
import '../../domain/model/aspect.dart';
import '../screens/aspect_screen.dart';
import 'aspect_icons.dart';

class AspectCard extends StatelessWidget {
  const AspectCard({
    super.key,
    required this.aspect,
    required this.color,
    required this.foregroundColor,
    this.isPlaying = false,
    this.onPlayPressed,
  });
  final Aspect aspect;
  final Color color;
  final Color foregroundColor;

  /// Whether this aspect's preview clip is the one currently playing — the
  /// control then offers to stop it rather than to start it.
  final bool isPlaying;

  /// Starts or stops this aspect's preview clip.
  ///
  /// `null` for an aspect with no bundled sounds, and then no preview control
  /// is drawn at all: a disabled button would promise audio the aspect does
  /// not have.
  final VoidCallback? onPlayPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark
        ? AppColors.surfaceContainerLowestDark
        : AppColors.surfaceContainerLowest;
    final borderColor =
        isDark ? AppColors.outlineVariantDark : AppColors.outlineVariant;
    final chevronColor =
        isDark ? AppColors.onSurfaceVariantDark : AppColors.onSurfaceVariant;

    void navigate() => Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (_) => AspectScreen(
              aspect: aspect,
              color: color,
              foregroundColor: foregroundColor,
            ),
          ),
        );
    final chevron = Icon(CupertinoIcons.chevron_right,
        size: 14, color: chevronColor);
    // A card with a preview control carries two trailing elements, and the
    // chevron is the outer one — Apple puts the disclosure chevron last and
    // any row-level accessory button to its left. It can only sit there as a
    // sibling of the navigate region, so on those cards it loses its own tap
    // target; the rest of the row still navigates. On a card without a
    // preview it stays inside the navigate region, where it is tappable.
    final hasPreview = onPlayPressed != null;

    // The preview control is a sibling of the navigate region, not a child of
    // it: `CLAUDE.md` → Accessibility asks every interactive element to be
    // reachable on its own, and an interactive node nested inside the card's
    // `Semantics(button: true, container: true)` would not be.
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              container: true,
              onTap: navigate,
              child: GestureDetector(
                onTap: navigate,
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(aspectIcon(aspect.iconKey),
                            size: 20, color: foregroundColor),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    aspect.title,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _ActivityTag(
                                  label: aspect.activityLabel,
                                  color: color,
                                  foregroundColor: foregroundColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              aspect.description,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (!hasPreview) ...[
                        const SizedBox(width: 8),
                        chevron,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (hasPreview) ...[
            _PreviewButton(
              aspectTitle: aspect.title,
              isPlaying: isPlaying,
              color: color,
              foregroundColor: foregroundColor,
              onPressed: onPlayPressed!,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
              child: chevron,
            ),
          ],
        ],
      ),
    );
  }
}

/// The play/stop control for one aspect's preview clip.
///
/// A [SemanticButton] rather than a bare `GestureDetector`, so it carries its
/// own label and activates on Space/Enter as `CLAUDE.md` → Accessibility
/// requires. Its colours are the card's own icon-tint pair, so it introduces
/// no contrast ratio the card did not already have.
class _PreviewButton extends StatelessWidget {
  const _PreviewButton({
    required this.aspectTitle,
    required this.isPlaying,
    required this.color,
    required this.foregroundColor,
    required this.onPressed,
  });
  final String aspectTitle;
  final bool isPlaying;
  final Color color;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SemanticButton(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(22),
      semanticLabel: isPlaying
          ? 'Stop preview sound'
          : 'Play preview sound for $aspectTitle',
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isPlaying ? CupertinoIcons.stop_fill : CupertinoIcons.play_fill,
          size: 18,
          color: foregroundColor,
        ),
      ),
    );
  }
}

class _ActivityTag extends StatelessWidget {
  const _ActivityTag({
    required this.label,
    required this.color,
    required this.foregroundColor,
  });
  final String label;
  final Color color;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
