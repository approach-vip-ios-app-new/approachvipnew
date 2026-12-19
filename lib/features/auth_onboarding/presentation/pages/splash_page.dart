import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/token_provider.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/datasources/auth_onboarding_remote_datasource.dart';

/// Swipeable 6-city welcome/splash onboarding carousel.
/// Swiping or tapping dots switches cities; tapping the screen goes to auth/welcome.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;
  bool _restoringSession = false;

  static const _cities = [
    (
      name: 'Los Angeles',
      asset: 'assets/welcome_screens/Los Angeles skyline at dusk.jpg',
    ),
    (
      name: 'Washington, DC',
      asset:
          'assets/welcome_screens/Washington, DC café-lined street at sunset.jpg',
    ),
    (
      name: 'New York City',
      asset:
          'assets/welcome_screens/New York City skyline and Brooklyn Bridge at dusk.jpg',
    ),
    (
      name: 'Miami',
      asset: 'assets/welcome_screens/Miami beachfront and turquoise ocean.jpg',
    ),
    (
      name: 'Charlotte',
      asset:
          'assets/welcome_screens/Charlotte skyline above a leafy park and lake.jpg',
    ),
    (
      name: 'Houston',
      asset: 'assets/welcome_screens/Houston skyline illuminated at twilight.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _restoreSessionIfAvailable();
  }

  Future<void> _restoreSessionIfAvailable() async {
    if (sl<AppConfig>().useMockData) return;
    final token = await sl<TokenProvider>().getIdToken();
    if (token == null || token.isEmpty || !mounted) return;

    setState(() => _restoringSession = true);
    final result = await sl<AuthOnboardingRemoteDataSource>().createSession();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() => _restoringSession = false);
        if (failure is AuthFailure) {
          if (failure.isBlocked) {
            context.go(AppRoutes.accountBlocked, extra: failure.message);
          }
          // Expired/invalid token: stay on splash/login.
          return;
        }
        // Transient network/server error with a saved token: keep user logged in.
        context.go(AppRoutes.nearby);
      },
      (user) {
        if (!user.inviteRedeemed) {
          context.go(AppRoutes.inviteCode);
        } else if (!user.onboarded) {
          context.go(AppRoutes.profileSetup);
        } else {
          context.go(AppRoutes.nearby);
        }
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToCity(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAuth() {
    if (_restoringSession) return;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _cities.length,
            onPageChanged: (index) => setState(() => _activeIndex = index),
            itemBuilder: (context, index) {
              final city = _cities[index];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openAuth,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      city.asset,
                      fit: BoxFit.cover,
                    ),
                    // Subtle vignette gradient for crisp white text contrast
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.4, 0.72, 1.0],
                          colors: [
                            Color(0x55000000),
                            Color(0x22000000),
                            Color(0x88000000),
                            Color(0xCC000000),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _cities[_activeIndex].name,
                            style: AppTypography.body(color: AppColors.white)
                                .copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Approachable',
                              maxLines: 1,
                              softWrap: false,
                              style: AppTypography.wordmark(
                                fontSize: 48,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'REAL CONNECTIONS\nIN REAL LIFE',
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              color: AppColors.white.withValues(alpha: 0.9),
                            ).copyWith(
                              fontSize: 12,
                              letterSpacing: 1.6,
                              height: 1.75,
                            ),
                          ),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
                // Interactive city dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_cities.length, (index) {
                    final active = index == _activeIndex;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _goToCity(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _openAuth,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 34),
                    child: Text(
                      'Tap to continue',
                      style: AppTypography.body(
                        color: AppColors.white.withValues(alpha: 0.65),
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
