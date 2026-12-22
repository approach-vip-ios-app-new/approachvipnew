import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/nearby_member.dart';
import '../bloc/nearby_bloc.dart';
import '../bloc/nearby_event.dart';
import '../bloc/nearby_state.dart';

/// Home discovery screen (`Home` tab) ported from `HomeScreen.tsx`.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    if (!sl<AppConfig>().useMockData) {
      context.read<NearbyBloc>().add(const HomeDiscoveryRequested());
    }
  }

  static String _heroAssetForCity(String city) {
    return switch (city) {
      'Los Angeles' => 'assets/welcome_screens/Los Angeles skyline at dusk.jpg',
      'Washington, DC' =>
        'assets/welcome_screens/Washington, DC café-lined street at sunset.jpg',
      'New York City' =>
        'assets/welcome_screens/New York City skyline and Brooklyn Bridge at dusk.jpg',
      'Miami' =>
        'assets/welcome_screens/Miami beachfront and turquoise ocean.jpg',
      'Charlotte' =>
        'assets/welcome_screens/Charlotte skyline above a leafy park and lake.jpg',
      'Houston' =>
        'assets/welcome_screens/Houston skyline illuminated at twilight.jpg',
      _ => 'assets/welcome_screens/Friends smiling together at a café.jpg',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: BlocBuilder<NearbyBloc, NearbyState>(
        builder: (context, state) {
          final loaded = state is NearbyLoaded ? state : const NearbyLoaded();
          final discovery = loaded.discovery;
          final cities = discovery?.cities ?? const ['All cities'];
          final categories = discovery?.categories ?? const [];
          final activities = loaded.filteredActivities;
          final pendingCount = discovery?.pendingRequestCount ?? 0;

          return Scaffold(
            backgroundColor: AppColors.darkBackground,
            body: ResponsiveContainer(
              maxWidth: 560,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 110),
                children: [
                  // Hero section
                  SizedBox(
                    height: 520,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (loaded.selectedCity == 'All cities')
                          const _AllCitiesHeroVideo()
                        else
                          Image.asset(
                            _heroAssetForCity(loaded.selectedCity),
                            fit: BoxFit.cover,
                          ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.45, 1.0],
                              colors: [
                                Color(0x88000000),
                                Color(0x55000000),
                                AppColors.darkBackground,
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top frosted bar
                                Row(
                                  children: [
                                    _GlassCircleButton(
                                      onTap: () =>
                                          context.go(AppRoutes.profile),
                                      child: const Icon(
                                        CupertinoIcons.person_2,
                                        size: 18,
                                        color: AppColors.cream,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _GlassPill(
                                        onTap: () => _openCitySheet(
                                          context,
                                          cities,
                                          loaded.selectedCity,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              CupertinoIcons.location_solid,
                                              size: 15,
                                              color: AppColors.cream,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                loaded.selectedCity,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.body(
                                                  color: AppColors.cream,
                                                ).copyWith(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              CupertinoIcons.chevron_down,
                                              size: 14,
                                              color: AppColors.cream,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _GlassCircleButton(
                                      onTap: () => _openSearchSheet(
                                        context,
                                        loaded.searchQuery,
                                      ),
                                      child: const Icon(
                                        CupertinoIcons.search,
                                        size: 18,
                                        color: AppColors.cream,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        _GlassCircleButton(
                                          onTap: () => context.push(
                                            AppRoutes.incomingWaves,
                                          ),
                                          child: const Icon(
                                            CupertinoIcons.bell,
                                            size: 18,
                                            color: AppColors.cream,
                                          ),
                                        ),
                                        if (pendingCount > 0)
                                          Positioned(
                                            right: -2,
                                            top: -2,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 5,
                                                vertical: 1,
                                              ),
                                              decoration: const BoxDecoration(
                                                color: AppColors.green,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '$pendingCount',
                                                style: const TextStyle(
                                                  color: AppColors.cream,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  'YOUR CITY. YOUR PEOPLE.',
                                  style: AppTypography.body(
                                    color: AppColors.cream.withValues(alpha: 0.75),
                                  ).copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Approach',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: AppTypography.wordmark(
                                      fontSize: 44,
                                      color: AppColors.cream,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Good company.\nA little closer.',
                                  style: AppTypography.body(
                                    color: AppColors.cream.withValues(alpha: 0.9),
                                  ).copyWith(fontSize: 18, height: 1.35),
                                ),
                                const SizedBox(height: 14),
                                _GlassPill(
                                  onTap: () => context.go(AppRoutes.scan),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Find your people',
                                        style: AppTypography.button(
                                          color: AppColors.cream,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        CupertinoIcons.arrow_up_right,
                                        size: 15,
                                        color: AppColors.cream,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // 3-column glass filter bar
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.cream.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: AppColors.cream
                                          .withValues(alpha: 0.15),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      _FilterTile(
                                        icon: CupertinoIcons.calendar,
                                        label: 'WHEN',
                                        value: loaded.selectedDate == null
                                            ? 'Any day'
                                            : _formatShortDate(
                                                loaded.selectedDate!,
                                              ),
                                        onTap: () => _openWhenSheet(
                                          context,
                                          loaded.selectedDate,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _FilterTile(
                                        icon: CupertinoIcons.location_solid,
                                        label: 'WHERE',
                                        value: loaded.selectedCity,
                                        onTap: () => _openCitySheet(
                                          context,
                                          cities,
                                          loaded.selectedCity,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _FilterTile(
                                        icon: CupertinoIcons.heart,
                                        label: 'TYPE',
                                        value: loaded.selectedCategory ??
                                            'Everything',
                                        onTap: () => _openCategorySheet(
                                          context,
                                          categories,
                                          loaded.selectedCategory,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Explore by type
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FIND YOUR SCENE',
                                  style: AppTypography.body(
                                    color:
                                        AppColors.cream.withValues(alpha: 0.5),
                                  ).copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Explore by type',
                                  style: AppTypography.pageTitle(
                                    fontSize: 24,
                                    color: AppColors.cream,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => context
                                  .read<NearbyBloc>()
                                  .add(const HomeCategorySelected(null)),
                              child: Text(
                                'All',
                                style: AppTypography.body(
                                  color: AppColors.cream.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 136,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final cat = categories[index];
                              final active =
                                  loaded.selectedCategory == cat.name;
                              return GestureDetector(
                                onTap: () => context
                                    .read<NearbyBloc>()
                                    .add(HomeCategorySelected(cat.name)),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 132,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.green
                                        : AppColors.inkSecondary,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.green
                                          : AppColors.cream
                                              .withValues(alpha: 0.1),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.cream
                                                  .withValues(alpha: 0.08),
                                            ),
                                            child: const Icon(
                                              CupertinoIcons.sparkles,
                                              size: 18,
                                              color: AppColors.cream,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.cream
                                                  .withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              '${cat.count}',
                                              style: TextStyle(
                                                color: AppColors.cream
                                                    .withValues(alpha: 0.75),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        cat.name,
                                        maxLines: 2,
                                        style: AppTypography.body(
                                          color: AppColors.cream,
                                        ).copyWith(
                                          fontWeight: FontWeight.w500,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Plan a meetup CTA
                        InkWell(
                          onTap: () => context.go(AppRoutes.activities),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.green.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.green.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      CupertinoIcons.sparkles,
                                      size: 18,
                                      color: AppColors.cream,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Browse activities',
                                      style: AppTypography.button(
                                        color: AppColors.cream,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(
                                  CupertinoIcons.arrow_up_right,
                                  size: 16,
                                  color: AppColors.cream,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Out in the city
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'WORTH LEAVING HOME FOR',
                                  style: AppTypography.body(
                                    color:
                                        AppColors.cream.withValues(alpha: 0.5),
                                  ).copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Out in the city',
                                  style: AppTypography.pageTitle(
                                    fontSize: 24,
                                    color: AppColors.cream,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => context.go(AppRoutes.activities),
                              child: Row(
                                children: [
                                  Text(
                                    'View all',
                                    style: AppTypography.body(
                                      color: AppColors.cream
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    CupertinoIcons.arrow_up_right,
                                    size: 14,
                                    color:
                                        AppColors.cream.withValues(alpha: 0.7),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (activities.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'No plans match just yet. Try another city or type.',
                              style: AppTypography.body(
                                color: AppColors.cream.withValues(alpha: 0.6),
                              ).copyWith(fontSize: 14),
                            ),
                          )
                        else
                          SizedBox(
                            height: 276,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: activities.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final item = activities[index];
                                return _HomeActivityCard(item: item);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static String _formatShortDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  void _openWhenSheet(BuildContext context, DateTime? currentDate) {
    final bloc = context.read<NearbyBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _WhenSheet(
        initialDate: currentDate,
        onApply: (date) => bloc.add(HomeDateSelected(date)),
      ),
    );
  }

  void _openCitySheet(
    BuildContext context,
    List<String> cities,
    String current,
  ) {
    final bloc = context.read<NearbyBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (sheetCtx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(
            'Choose a city',
            style: AppTypography.pageTitle(fontSize: 26, color: AppColors.ink),
          ),
          const SizedBox(height: 16),
          ...cities.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppButton(
                label: c,
                variant: c == current
                    ? AppButtonVariant.green
                    : AppButtonVariant.light,
                onPressed: () {
                  bloc.add(HomeCitySelected(c));
                  Navigator.pop(sheetCtx);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openCategorySheet(
    BuildContext context,
    List<HomeCategoryItem> categories,
    String? current,
  ) {
    final bloc = context.read<NearbyBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (sheetCtx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(
            'Explore by type',
            style: AppTypography.pageTitle(fontSize: 26, color: AppColors.ink),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppButton(
              label: 'All types',
              variant: current == null
                  ? AppButtonVariant.green
                  : AppButtonVariant.light,
              onPressed: () {
                bloc.add(const HomeCategorySelected(null));
                Navigator.pop(sheetCtx);
              },
            ),
          ),
          ...categories.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppButton(
                label: c.name,
                variant: c.name == current
                    ? AppButtonVariant.green
                    : AppButtonVariant.light,
                onPressed: () {
                  bloc.add(HomeCategorySelected(c.name));
                  Navigator.pop(sheetCtx);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSearchSheet(BuildContext context, String initialQuery) {
    final bloc = context.read<NearbyBloc>();
    final controller = TextEditingController(text: initialQuery);
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          24 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Find a plan',
              style:
                  AppTypography.pageTitle(fontSize: 26, color: AppColors.ink),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller,
              hintText: 'Events, cafés, and more',
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Search',
              variant: AppButtonVariant.green,
              onPressed: () {
                bloc.add(HomeSearchChanged(controller.text));
                Navigator.pop(sheetCtx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WhenSheet extends StatefulWidget {
  const _WhenSheet({
    required this.initialDate,
    required this.onApply,
  });

  final DateTime? initialDate;
  final ValueChanged<DateTime?> onApply;

  @override
  State<_WhenSheet> createState() => _WhenSheetState();
}

class _WhenSheetState extends State<_WhenSheet> {
  late DateTime? _selectedDate = widget.initialDate;

  String get _displayDate {
    final d = _selectedDate;
    if (d == null) return 'dd-mm-yyyy';
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day-$month-${d.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: ResponsiveContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'When are you free?',
              style: AppTypography.pageTitle(
                fontSize: 28,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Date',
              style: AppTypography.body(color: AppColors.ink)
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _displayDate,
                      style: AppTypography.body(
                        color: _selectedDate == null
                            ? AppColors.ink.withValues(alpha: 0.75)
                            : AppColors.ink,
                      ).copyWith(fontSize: 16),
                    ),
                    const Icon(
                      CupertinoIcons.calendar,
                      size: 20,
                      color: AppColors.ink,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'Show plans',
              variant: AppButtonVariant.green,
              onPressed: () {
                widget.onApply(_selectedDate);
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  widget.onApply(null);
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Any day',
                  style: AppTypography.button(color: AppColors.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.cream.withValues(alpha: 0.08),
              border: Border.all(
                color: AppColors.cream.withValues(alpha: 0.2),
              ),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.cream.withValues(alpha: 0.18),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 88,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cream.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cream.withValues(alpha: 0.1),
                ),
                child: Icon(icon, size: 15, color: AppColors.cream),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                      color: AppColors.cream.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.cream,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeActivityCard extends StatelessWidget {
  const _HomeActivityCard({required this.item});

  final HomeActivityPreview item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/activities/${item.id}'),
      child: Container(
        width: 264,
        decoration: BoxDecoration(
          color: AppColors.inkSecondary,
          borderRadius: BorderRadius.circular(24),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cream.withValues(alpha: 0.12)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 132,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: AppColors.darkBackground,
                      child: Center(
                        child: Icon(
                          CupertinoIcons.calendar,
                          size: 38,
                          color: AppColors.cream.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppColors.darkBackground.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.cream.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              item.dayNumber,
                              style: AppTypography.wordmark(
                                fontSize: 18,
                                color: AppColors.cream,
                              ),
                            ),
                            Text(
                              item.monthShort,
                              style: TextStyle(
                                fontSize: 10,
                                letterSpacing: 0.8,
                                color: AppColors.cream.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.location_solid,
                            size: 13,
                            color: AppColors.cream.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${item.city} · ${item.area}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.cream.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.wordmark(
                          fontSize: 18,
                          color: AppColors.cream,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        item.dateTimeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.cream.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllCitiesHeroVideo extends StatefulWidget {
  const _AllCitiesHeroVideo();

  @override
  State<_AllCitiesHeroVideo> createState() => _AllCitiesHeroVideoState();
}

class _AllCitiesHeroVideoState extends State<_AllCitiesHeroVideo>
    with WidgetsBindingObserver {
  late final VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = VideoPlayerController.asset(
      'assets/videos/all_cities.mp4',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    )
      ..setLooping(true)
      ..setVolume(0)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.play();
      });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _controller.value.isInitialized &&
        !_controller.value.isPlaying) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const ColoredBox(color: AppColors.darkBackground);
    }
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller.value.size.width,
          height: _controller.value.size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
