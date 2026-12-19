import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_colors.dart';
import '../../domain/model/attribution.dart';
import '../../viewmodel/credits_state.dart';
import '../../viewmodel/credits_viewmodel.dart';

/// The in-app credit for every bundled clip whose licence requires one.
///
/// `CLAUDE.md` → Audio licensing: a Creative Commons Attribution clip must be
/// credited to the people the app is distributed to, not only to whoever
/// reads `AUDIO_CREDITS.md`, so no CC-BY clip may ship before this screen
/// exists. It lists whatever [CreditsViewModel] returns — the count is never
/// written down here, so a clip added or re-sourced under a different licence
/// changes this screen without anyone editing it.
///
/// The source link is selectable text rather than a tappable link: opening a
/// URL needs a launcher dependency, and a credits screen is not worth adding
/// one for. A user can select and copy it.
class CreditsScreen extends StatefulWidget {
  /// [viewModel] is injected only by tests, which seed a state instead of
  /// reading the bundle.
  const CreditsScreen({super.key, this.viewModel});

  final CreditsViewModel? viewModel;

  /// Creative Commons Attribution obliges a licensee to say that the work was
  /// changed. Every clip went through the same pipeline
  /// (`AUDIO_CREDITS.md` → "How these clips were modified"), so one sentence
  /// covers the set; a per-clip record would repeat it two dozen times
  /// without telling a reader anything more.
  static const modificationNote =
      'Every sound listed here was changed for use in Phonix: trimmed, '
      'downmixed to mono, level-matched, faded in and out, and re-encoded '
      'as MP3.';

  static const introduction =
      'These sounds are used under the Creative Commons Attribution licence, '
      'which asks that each one be credited to the person who recorded it.';

  static const emptyMessage =
      'No sound in this app needs a credit. Every clip bundled today is '
      'public domain.';

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  late final CreditsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? CreditsViewModel();
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldColor = isDark
        ? AppColors.surfaceContainerLowDark
        : AppColors.surfaceContainerLow;

    return Scaffold(
      backgroundColor: scaffoldColor,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                backgroundColor: scaffoldColor,
                surfaceTintColor: Colors.transparent,
                title: const Text('Audio credits'),
              ),
              ...switch (_viewModel.state) {
                CreditsStateLoading() => const [_CreditsLoading()],
                CreditsStateLoaded(:final credits) => _loadedSlivers(credits),
                CreditsStateError(:final message) => [
                  _CreditsMessage(message: message),
                ],
              },
            ],
          );
        },
      ),
    );
  }

  List<Widget> _loadedSlivers(List<Attribution> credits) {
    if (credits.isEmpty) {
      return const [_CreditsMessage(message: CreditsScreen.emptyMessage)];
    }
    return [
      const SliverToBoxAdapter(child: _CreditsPreamble()),
      SliverList.separated(
        // Whatever the repository returned, never a fixed count.
        itemCount: credits.length,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            index == credits.length - 1 ? 40 : 0,
          ),
          child: _CreditRow(attribution: credits[index]),
        ),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
      ),
    ];
  }
}

/// The two static sentences above the list: what the list is, and that the
/// clips were modified.
class _CreditsPreamble extends StatelessWidget {
  const _CreditsPreamble();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariant;
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: textColor);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(CreditsScreen.introduction, style: style),
          const SizedBox(height: 12),
          Text(CreditsScreen.modificationNote, style: style),
        ],
      ),
    );
  }
}

/// One credit: the sound's name, its author, its licence and a link back.
///
/// The four lines are announced as a single node so a screen reader user
/// hears one credit per swipe instead of four fragments, and so the link is
/// read as part of the credit it belongs to.
class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.attribution});

  final Attribution attribution;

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
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label:
          '${attribution.soundName}, by ${attribution.author}. '
          'Licence: ${attribution.licence}. '
          'Source: ${attribution.url}',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              attribution.soundName,
              style: textTheme.titleSmall?.copyWith(color: primaryTextColor),
            ),
            const SizedBox(height: 4),
            Text(
              'by ${attribution.author}',
              style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
            ),
            const SizedBox(height: 2),
            Text(
              attribution.licence,
              style: textTheme.bodySmall?.copyWith(color: secondaryTextColor),
            ),
            const SizedBox(height: 8),
            SelectableText(
              attribution.url,
              style: textTheme.bodySmall?.copyWith(color: primaryTextColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// A centred sentence filling the body — the error and the nothing-to-credit
/// cases, which both have one thing to say and no list to show.
class _CreditsMessage extends StatelessWidget {
  const _CreditsMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariant;

    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}

/// The wait while every aspect is read.
class _CreditsLoading extends StatelessWidget {
  const _CreditsLoading();

  @override
  Widget build(BuildContext context) {
    return const SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(semanticsLabel: 'Loading credits'),
        ),
      ),
    );
  }
}
