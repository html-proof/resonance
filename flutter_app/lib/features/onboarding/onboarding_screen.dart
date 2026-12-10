import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers.dart';
import '../../core/utils/debouncer.dart';
import '../../domain/entities/personalization.dart';
import '../../shared/extensions/navigation.dart';
import '../../shared/widgets/artwork.dart';
import '../../shared/widgets/states.dart';
import 'onboarding_controller.dart';

/// First-run setup: languages, then artists, then genres. Every step can be
/// skipped. With [editing] it changes saved preferences instead.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.editing = false});

  final bool editing;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 3;

  final _pages = PageController();
  int _step = 0;
  bool _saving = false;
  bool _loadingSaved = false;

  /// Languages the artist list was last loaded for.
  List<String>? _artistLanguages;

  @override
  void initState() {
    super.initState();
    if (widget.editing) {
      _loadingSaved = true;
      ref
          .read(personalizationRepositoryProvider)
          .preferences()
          .then((saved) {
            if (!mounted) return;
            ref.read(onboardingControllerProvider.notifier).load(saved);
            setState(() => _loadingSaved = false);
          })
          .catchError((Object error) {
            if (!mounted) return;
            setState(() => _loadingSaved = false);
            context.showMessage(describeError(error));
          });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    if (step == 1) {
      final languages = ref.read(onboardingControllerProvider).languages;
      if (_artistLanguages == null ||
          !_sameList(_artistLanguages!, languages)) {
        _artistLanguages = languages;
        ref.read(artistBrowserProvider.notifier).load(languages);
      }
    }
    setState(() => _step = step);
    _pages.animateToPage(
      step,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  static bool _sameList(List<String> a, List<String> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

  Future<void> _next() async {
    if (_step < _steps - 1) {
      _goTo(_step + 1);
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(onboardingControllerProvider.notifier).save();
      if (!mounted) return;
      if (widget.editing) {
        context.showMessage('Saved. Your home will reflect your choices.');
        context.pop();
      }
      // First run: the router moves on to Home.
    } on Object catch (error) {
      if (mounted) context.showMessage(describeError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _back() {
    if (_step > 0) {
      _goTo(_step - 1);
    } else if (widget.editing) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = ref.watch(onboardingControllerProvider);
    // Keeps the artist list alive while its page is off screen.
    ref.listen(artistBrowserProvider, (_, _) {});
    final count = switch (_step) {
      0 => draft.languages.length,
      1 => draft.artists.length,
      _ => draft.genres.length,
    };
    final last = _step == _steps - 1;
    return PopScope(
      canPop: _step == 0 && widget.editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _back();
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.16),
                theme.colorScheme.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: _loadingSaved
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: (_step > 0 || widget.editing)
                                  ? _back
                                  : null,
                              icon: Icon(
                                widget.editing && _step == 0
                                    ? Icons.close_rounded
                                    : Icons.arrow_back_rounded,
                              ),
                            ),
                            Expanded(
                              child: _StepIndicator(step: _step, steps: _steps),
                            ),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : (last ? _finish : () => _goTo(_step + 1)),
                              child: Text(widget.editing ? 'Next' : 'Skip'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView(
                          controller: _pages,
                          physics: const NeverScrollableScrollPhysics(),
                          children: const [
                            _LanguagesStep(),
                            _ArtistsStep(),
                            _GenresStep(),
                          ],
                        ),
                      ),
                      _BottomBar(
                        label: last
                            ? (widget.editing ? 'Save' : 'Start listening')
                            : 'Continue',
                        hint: count == 0 ? 'Optional' : '$count selected',
                        busy: _saving,
                        onPressed: _next,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Step ${step + 1} of $steps',
      child: Row(
        children: [
          for (var i = 0; i < steps; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step
                      ? theme.colorScheme.primary
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.label,
    required this.hint,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final String hint;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                hint,
                key: ValueKey(hint),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          FilledButton(
            onPressed: busy ? null : onPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size(160, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            child: busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(label),
          ),
        ],
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A grid that fits as many columns as the width allows.
SliverGridDelegate _grid(double extent, {double ratio = 1}) =>
    SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: extent,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: ratio,
    );

// -----------------------------------------------------------------------------
// Languages

class _LanguagesStep extends ConsumerWidget {
  const _LanguagesStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(onboardingLanguagesProvider);
    final chosen = ref.watch(
      onboardingControllerProvider.select((d) => d.languages),
    );
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: _StepHeader(
            title: 'Which languages do you listen to?',
            subtitle:
                'Pick as many as you like. The first one leads your home.',
          ),
        ),
        ...languages.when(
          loading: () => [
            const SliverToBoxAdapter(child: LoadingSkeleton.list(count: 4)),
          ],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorState(
                error: error,
                onRetry: () => ref.invalidate(onboardingLanguagesProvider),
              ),
            ),
          ],
          data: (options) => [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                gridDelegate: _grid(190, ratio: 1.25),
                itemCount: options.length,
                itemBuilder: (context, i) {
                  final option = options[i];
                  final rank = chosen.indexOf(option.name);
                  return _LanguageCard(
                    option: option,
                    rank: rank < 0 ? null : rank + 1,
                    onTap: () => ref
                        .read(onboardingControllerProvider.notifier)
                        .toggleLanguage(option.name),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.option, required this.onTap, this.rank});

  final LanguageOption option;
  final int? rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = rank != null;
    final accent = option.accent;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.name}, ${option.nativeName}',
      child: AnimatedScale(
        scale: selected ? 1 : 0.97,
        duration: const Duration(milliseconds: 180),
        child: Material(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: selected ? accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: selected ? 0.85 : 0.45),
                    accent.withValues(alpha: selected ? 0.35 : 0.12),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -6,
                    bottom: -22,
                    child: Text(
                      option.glyph,
                      style: TextStyle(
                        fontSize: 96,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (option.nativeName != option.name)
                          Text(
                            option.nativeName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: selected
                          ? CircleAvatar(
                              key: ValueKey(rank),
                              radius: 13,
                              backgroundColor: Colors.white,
                              child: Text(
                                '$rank',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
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

// -----------------------------------------------------------------------------
// Artists

class _ArtistsStep extends ConsumerStatefulWidget {
  const _ArtistsStep();

  @override
  ConsumerState<_ArtistsStep> createState() => _ArtistsStepState();
}

class _ArtistsStepState extends ConsumerState<_ArtistsStep>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  final _debounce = Debouncer(const Duration(milliseconds: 350));

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    _debounce.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce(() {
      final languages = ref.read(onboardingControllerProvider).languages;
      ref
          .read(artistBrowserProvider.notifier)
          .load(languages, query: value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final browser = ref.watch(artistBrowserProvider);
    final chosen = ref.watch(
      onboardingControllerProvider.select((d) => d.artists),
    );
    final theme = Theme.of(context);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        const SliverToBoxAdapter(
          child: _StepHeader(
            title: 'Choose artists you like',
            subtitle: 'We start your mixes with them. Search for anyone.',
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: _onQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search artists',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _search,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            _onQuery('');
                          },
                        ),
                ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        if (browser.artists.isEmpty && browser.loading)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: _grid(132, ratio: 0.78),
              itemCount: 9,
              itemBuilder: (_, _) => const Shimmer(
                child: Column(
                  children: [
                    SkeletonBox(width: 96, height: 96, radius: 48),
                    SizedBox(height: 8),
                    SkeletonBox(width: 72, height: 12),
                  ],
                ),
              ),
            ),
          )
        else if (browser.artists.isEmpty && browser.error != null)
          SliverToBoxAdapter(
            child: ErrorState(
              error: browser.error!,
              onRetry: () => ref
                  .read(artistBrowserProvider.notifier)
                  .load(
                    ref.read(onboardingControllerProvider).languages,
                    query: browser.query,
                  ),
            ),
          )
        else if (browser.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.person_search_rounded,
              title: browser.query.isEmpty
                  ? 'No suggestions yet'
                  : 'No artists match “${browser.query}”',
              message: browser.query.isEmpty
                  ? 'Search for an artist you like, or skip this step.'
                  : 'Try another spelling.',
              compact: true,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: _grid(132, ratio: 0.78),
              itemCount: browser.artists.length,
              itemBuilder: (context, i) {
                final artist = browser.artists[i];
                return _ArtistTile(
                  artist: artist,
                  selected: chosen.contains(artist.seokey),
                  onTap: () {
                    final ok = ref
                        .read(onboardingControllerProvider.notifier)
                        .toggleArtist(artist);
                    if (!ok) {
                      context.showMessage(
                        'You can pick up to '
                        '${OnboardingController.maxArtists} artists.',
                      );
                    }
                  },
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: browser.loading
                    ? const CircularProgressIndicator()
                    : browser.error != null
                    ? TextButton.icon(
                        onPressed: () =>
                            ref.read(artistBrowserProvider.notifier).loadMore(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(describeError(browser.error!)),
                      )
                    : browser.hasMore
                    ? OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(artistBrowserProvider.notifier).loadMore(),
                        icon: const Icon(Icons.explore_rounded),
                        label: const Text('Discover more'),
                      )
                    : Text(
                        'That is everyone for now.',
                        style: theme.textTheme.bodySmall,
                      ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ArtistTile extends StatelessWidget {
  const _ArtistTile({
    required this.artist,
    required this.selected,
    required this.onTap,
  });

  final OnboardingArtist artist;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: artist.name,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.biggest.shortestSide.clamp(
                      40.0,
                      112.0,
                    );
                    return AnimatedScale(
                      scale: selected ? 0.92 : 1,
                      duration: const Duration(milliseconds: 160),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ArtworkWidget(
                            url: artist.image,
                            size: size,
                            circle: true,
                            icon: Icons.person_rounded,
                          ),
                          AnimatedOpacity(
                            opacity: selected ? 1 : 0,
                            duration: const Duration(milliseconds: 160),
                            child: Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.55,
                                ),
                                border: Border.all(
                                  color: theme.colorScheme.primary,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                artist.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Genres

class _GenresStep extends ConsumerWidget {
  const _GenresStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = ref.watch(onboardingGenresProvider);
    final chosen = ref.watch(
      onboardingControllerProvider.select((d) => d.genres),
    );
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: _StepHeader(
            title: 'What moods and genres?',
            subtitle: 'Pick a few to shape your daily mixes.',
          ),
        ),
        ...genres.when(
          loading: () => [
            const SliverToBoxAdapter(child: LoadingSkeleton.list(count: 4)),
          ],
          error: (error, _) => [
            SliverToBoxAdapter(
              child: ErrorState(
                error: error,
                onRetry: () => ref.invalidate(onboardingGenresProvider),
              ),
            ),
          ],
          data: (options) => [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid.builder(
                gridDelegate: _grid(200, ratio: 1.6),
                itemCount: options.length,
                itemBuilder: (context, i) {
                  final option = options[i];
                  return _GenreCard(
                    option: option,
                    selected: chosen.contains(option.id),
                    onTap: () => ref
                        .read(onboardingControllerProvider.notifier)
                        .toggleGenre(option.id),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenreCard extends StatelessWidget {
  const _GenreCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final GenreOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = option.accent;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? [accent, accent.withValues(alpha: 0.6)]
                : [
                    accent.withValues(alpha: 0.22),
                    theme.colorScheme.surfaceContainerHigh,
                  ],
          ),
          border: Border.all(
            color: selected ? Colors.white.withValues(alpha: 0.8) : accent,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : null,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    option.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.9)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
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
