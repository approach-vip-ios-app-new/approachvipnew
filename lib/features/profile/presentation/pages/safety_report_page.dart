import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/config/app_config.dart';
import 'package:approachable/core/di/injection_container.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class SafetyReportPage extends StatefulWidget {
  const SafetyReportPage({
    super.key,
    this.memberId,
    this.memberName = 'this member',
  });

  final String? memberId;
  final String memberName;

  @override
  State<SafetyReportPage> createState() => _SafetyReportPageState();
}

class _SafetyReportPageState extends State<SafetyReportPage> {
  static const _reasons = [
    'Inappropriate messages',
    'Fake profile',
    'Made me feel unsafe',
    'Spam',
  ];

  String? _doneMessage;
  bool _submitting = false;

  Future<void> _block() async {
    final id = widget.memberId;
    final isMock = !sl.isRegistered<AppConfig>() || sl<AppConfig>().useMockData;
    if (!isMock && (id == null || id.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not identify this member.')),
      );
      return;
    }
    setState(() => _submitting = true);
    if (!isMock && id != null && id.isNotEmpty) {
      final res = await sl<ProfileRemoteDataSource>().blockMember(id);
      if (!mounted) return;
      final failure = res.fold<String?>((f) => f.message, (_) => null);
      if (failure != null) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure)),
        );
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _doneMessage = '${widget.memberName} is blocked';
    });
  }

  Future<void> _report(String reason) async {
    final id = widget.memberId;
    final isMock = !sl.isRegistered<AppConfig>() || sl<AppConfig>().useMockData;
    if (!isMock && (id == null || id.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not identify this member.')),
      );
      return;
    }
    setState(() => _submitting = true);
    if (!isMock && id != null && id.isNotEmpty) {
      final res = await sl<ProfileRemoteDataSource>().submitReport(
        memberId: id,
        reason: reason,
      );
      if (!mounted) return;
      final failure = res.fold<String?>((f) => f.message, (_) => null);
      if (failure != null) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure)),
        );
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _doneMessage = 'Report sent';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: _doneMessage != null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _doneMessage!,
                          style: AppTypography.pageTitle(fontSize: 28),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "They won't know you reported or blocked them.",
                          style: AppTypography.body(color: AppColors.mute),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          label: 'Done',
                          onPressed: () {
                            if (context.canPop()) context.pop();
                          },
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppIconButton(
                          icon: CupertinoIcons.back,
                          onPressed: () {
                            if (context.canPop()) context.pop();
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Safety',
                        style: AppTypography.pageTitle(fontSize: 32),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "They won't know you reported or blocked them.",
                        style: AppTypography.body(color: AppColors.mute),
                      ),
                      const SizedBox(height: 20),
                      Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: _submitting ? null : _block,
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.nosign,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Block ${widget.memberName}',
                                  style: AppTypography.body(
                                    color: Theme.of(context).colorScheme.error,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'REPORT',
                        style: AppTypography.body(color: AppColors.mute)
                            .copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < _reasons.length; i++) ...[
                              ListTile(
                                leading: const Icon(
                                  CupertinoIcons.flag,
                                  size: 18,
                                  color: AppColors.mute,
                                ),
                                title: Text(
                                  _reasons[i],
                                  style: AppTypography.body(),
                                ),
                                onTap: _submitting
                                    ? null
                                    : () => _report(_reasons[i]),
                              ),
                              if (i < _reasons.length - 1)
                                const Divider(
                                  height: 1,
                                  color: AppColors.line,
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
