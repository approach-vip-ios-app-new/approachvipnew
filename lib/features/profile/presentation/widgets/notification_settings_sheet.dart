import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/datasources/notifications_remote_datasource.dart';

/// M8 notification preferences bottom sheet backed by `GET/PUT me/notification-settings/`.
class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (_) => const NotificationSettingsSheet(),
    );
  }

  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  bool _loading = true;
  bool _proximity = true;
  bool _connectionLive = true;
  bool _waveReceived = true;
  bool _waveAccepted = true;
  bool _newMessage = true;
  bool _newActivity = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (sl<AppConfig>().useMockData) {
      setState(() => _loading = false);
      return;
    }
    final res = await sl<NotificationsRemoteDataSource>().getNotificationSettings();
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _loading = false),
      (json) {
        final s = (json['notificationSettings'] as Map<String, dynamic>?) ?? json;
        setState(() {
          _proximity = (s['proximity'] as bool?) ?? true;
          _connectionLive = (s['connectionLive'] as bool?) ?? true;
          _waveReceived = (s['waveReceived'] as bool?) ?? true;
          _waveAccepted = (s['waveAccepted'] as bool?) ?? true;
          _newMessage = (s['newMessage'] as bool?) ?? true;
          _newActivity = (s['newActivity'] as bool?) ?? true;
          _loading = false;
        });
      },
    );
  }

  Future<void> _save() async {
    if (sl<AppConfig>().useMockData) return;
    final res =
        await sl<NotificationsRemoteDataSource>().updateNotificationSettings(
      proximity: _proximity,
      connectionLive: _connectionLive,
      waveReceived: _waveReceived,
      waveAccepted: _waveAccepted,
      newMessage: _newMessage,
      newActivity: _newActivity,
    );
    if (!mounted) return;
    res.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
      (_) {},
    );
  }

  Widget _toggle(String title, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.body(color: AppColors.ink),
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.green,
          onChanged: (v) {
            onChanged(v);
            _save();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: AppTypography.pageTitle(
                  fontSize: 28,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose which alerts you want to receive.',
                style: AppTypography.body(color: AppColors.mute),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator.adaptive(),
                  ),
                )
              else ...[
                _toggle(
                  'Proximity alerts (200 ft)',
                  _proximity,
                  (v) => setState(() => _proximity = v),
                ),
                _toggle(
                  'Connection live nearby',
                  _connectionLive,
                  (v) => setState(() => _connectionLive = v),
                ),
                _toggle(
                  'Wave received',
                  _waveReceived,
                  (v) => setState(() => _waveReceived = v),
                ),
                _toggle(
                  'Wave accepted',
                  _waveAccepted,
                  (v) => setState(() => _waveAccepted = v),
                ),
                _toggle(
                  'New messages',
                  _newMessage,
                  (v) => setState(() => _newMessage = v),
                ),
                _toggle(
                  'New activities nearby',
                  _newActivity,
                  (v) => setState(() => _newActivity = v),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
