import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            child: Column(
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
                const Spacer(),
                Text(
                  'Tap to discover',
                  style: AppTypography.pageTitle(
                    fontSize: 34,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 44),
                GestureDetector(
                  onTap: () {
                    context
                        .read<NearbyBloc>()
                        .add(const NearbyMembersRequested());
                    context.push(AppRoutes.scanResults);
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
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
