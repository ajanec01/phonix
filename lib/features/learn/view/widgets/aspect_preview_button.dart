import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../core/widgets/semantic_button.dart';

/// The play/stop control for one aspect's preview clip.
///
/// A [SemanticButton] rather than a bare `GestureDetector`, so it carries its
/// own label and activates on Space/Enter as `CLAUDE.md` → Accessibility
/// requires. Its colours are supplied by the card that hosts it — the same
/// icon-tint pair — so it introduces no contrast ratio the card did not
/// already have.
class AspectPreviewButton extends StatelessWidget {
  const AspectPreviewButton({
    super.key,
    required this.aspectTitle,
    required this.isPlaying,
    required this.color,
    required this.foregroundColor,
    required this.onPressed,
  });

  /// Names the aspect in the play label, so a screen reader user hears which
  /// of a list of identical controls they are on.
  final String aspectTitle;

  /// Whether this aspect's clip is the one playing — the control then offers
  /// to stop it rather than to start it.
  final bool isPlaying;

  /// The aspect's accent colour, drawn at 12% behind the icon.
  final Color color;

  /// The on-colour for [color]; tints the icon.
  final Color foregroundColor;

  /// Starts or stops the preview clip.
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
