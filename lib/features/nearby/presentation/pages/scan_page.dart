import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/network/live_location_tracker.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../data/datasources/live_remote_datasource.dart';
import '../bloc/nearby_bloc.dart';
import '../bloc/nearby_event.dart';
import 'nearby_map_page.dart';

/// Forest-green Scan tab ported from `ScanScreen` in `RealScreens.tsx`.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  bool _isLive = false;
  String? _liveReason;
  bool _busyLive = false;
  bool _syncingLive = false;
  bool _sendingLocation = false;
  bool _tappingScan = false;
  DateTime? _lastLocationSentAt;

  @override
  void initState() {
    super.initState();
    _syncLiveStatus();
  }

  Future<void> _syncLiveStatus() async {
    if (sl<AppConfig>().useMockData || _syncingLive) return;
    _syncingLive = true;
    try {
      final res = await sl<LiveRemoteDataSource>().getLiveStatus();
      if (!mounted) return;
      res.fold((_) {}, (json) async {
        final active = json['active'] as bool? ?? json['session'] != null;
        final session = json['session'] as Map<String, dynamic>?;
        setState(() {
          _isLive = active;
          _liveReason = (session?['reason'] ?? json['reason']) as String?;
        });
        if (active) {
          await _sendCurrentLocation();
        }
      });
    } finally {
      _syncingLive = false;
    }
  }

  Future<void> _sendCurrentLocation({bool force = false}) async {
    if (sl<AppConfig>().useMockData || _sendingLocation) return;
    if (!force &&
        _lastLocationSentAt != null &&
        DateTime.now().difference(_lastLocationSentAt!) <
            const Duration(seconds: 20)) {
      return;
    }
    _sendingLocation = true;
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Turn on GPS location to find people nearby.')),
          );
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission is required to see nearby members.')),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      await sl<LiveRemoteDataSource>().updateLocation(
        lat: pos.latitude,
        lng: pos.longitude,
      );
      _lastLocationSentAt = DateTime.now();
    } finally {
      _sendingLocation = false;
    }
  }

  Future<void> _stopLive() async {
    setState(() => _busyLive = true);
    if (!sl<AppConfig>().useMockData) {
      final res = await sl<LiveRemoteDataSource>().stopLive();
      if (!mounted) return;
      res.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
          setState(() => _busyLive = false);
        },
        (_) {
          if (sl.isRegistered<LiveLocationTracker>()) {
            sl<LiveLocationTracker>().stop();
          }
          setState(() {
            _isLive = false;
            _liveReason = null;
            _busyLive = false;
          });
        },
      );
      return;
    }
    setState(() {
      _isLive = false;
      _liveReason = null;
      _busyLive = false;
    });
  }

  Future<void> _openGoLiveSheet() async {
    var selectedReason = 'coffee';
    int? selectedDuration = 60;
    const reasons = [
      ('coffee', 'Coffee'),
      ('drinks', 'Drinks'),
      ('workout', 'Workout'),
      ('work', 'Work'),
    ];
    const durations = [
      (60, '1 hour'),
      (120, '2 hours'),
      (null, 'Until turned off'),
    ];

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Theme(
          data: AppTheme.light,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Go live',
                    style: AppTypography.pageTitle(
                      fontSize: 28,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose why you are open to meeting and for how long.',
                    style: AppTypography.body(color: AppColors.mute),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Reason',
                    style: AppTypography.body(color: AppColors.ink)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in reasons)
                        AppChip(
                          label: label,
                          selected: selectedReason == value,
                          onTap: () =>
                              setSheetState(() => selectedReason = value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Duration',
                    style: AppTypography.body(color: AppColors.ink)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in durations)
                        AppChip(
                          label: label,
                          selected: selectedDuration == value,
                          onTap: () =>
                              setSheetState(() => selectedDuration = value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Start Live Session',
                    variant: AppButtonVariant.green,
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _busyLive = true);
    if (!sl<AppConfig>().useMockData) {
      final res = await sl<LiveRemoteDataSource>().goLive(
        reason: selectedReason,
        durationMinutes: selectedDuration,
      );
      if (!mounted) return;
      res.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
          setState(() => _busyLive = false);
        },
        (_) async {
          setState(() {
            _isLive = true;
            _liveReason = selectedReason;
            _busyLive = false;
          });
          await _sendCurrentLocation(force: true);
          if (sl.isRegistered<LiveLocationTracker>()) {
            sl<LiveLocationTracker>().start();
          }
        },
      );
      return;
    }
    setState(() {
      _isLive = true;
      _liveReason = selectedReason;
      _busyLive = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: SafeArea(
        child: ResponsiveContainer(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 36,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Scan',
                      style: AppTypography.wordmark(
                        fontSize: 24,
                        color: AppColors.cream,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final bloc = context.read<NearbyBloc>();
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider<NearbyBloc>.value(
                              value: bloc,
                              child: const NearbyMapPage(),
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.cream,
                        side: BorderSide(
                          color: AppColors.cream.withValues(alpha: 0.4),
                        ),
                        shape: const StadiumBorder(),
                      ),
                      icon: const CircleAvatar(
                        radius: 3.5,
                        backgroundColor: AppColors.cream,
                      ),
                      label: const Text('Map'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tap to discover',
                  style: AppTypography.pageTitle(
                    fontSize: 34,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () async {
                    if (_tappingScan) return;
                    _tappingScan = true;
                    try {
                      final bloc = context.read<NearbyBloc>();
                      final router = GoRouter.of(context);
                      if (_isLive && !sl<AppConfig>().useMockData) {
                        await _sendCurrentLocation();
                      }
                      bloc.add(const NearbyMembersRequested());
                      await router.push(AppRoutes.scanResults);
                    } finally {
                      _tappingScan = false;
                    }
                  },
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (_, _) {
                            final t = _pulseController.value;
                            return Transform.scale(
                              scale: 0.8 + (t * 0.6),
                              child: Container(
                                width: 176,
                                height: 176,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.cream
                                        .withValues(alpha: (1 - t) * 0.55),
                                    width: 2,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Container(
                          width: 168,
                          height: 168,
                          decoration: const BoxDecoration(
                            color: AppColors.cream,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              'A',
                              style: AppTypography.wordmark(
                                fontSize: 56,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLive)
                  Column(
                    children: [
                      Text(
                        'Live · ${_liveReason != null ? _liveReason![0].toUpperCase() + _liveReason!.substring(1) : 'Active'}',
                        style: AppTypography.body(color: AppColors.cream)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: _busyLive ? 'Stopping…' : 'Stop Live',
                        variant: AppButtonVariant.light,
                        size: AppButtonSize.small,
                        expand: false,
                        onPressed: _busyLive ? null : _stopLive,
                      ),
                    ],
                  )
                else
                  AppButton(
                    label: _busyLive ? 'Starting…' : 'Go Live',
                    variant: AppButtonVariant.light,
                    size: AppButtonSize.small,
                    expand: false,
                    onPressed: _busyLive ? null : _openGoLiveSheet,
                  ),
                const SizedBox(height: 16),
              ],
            ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
