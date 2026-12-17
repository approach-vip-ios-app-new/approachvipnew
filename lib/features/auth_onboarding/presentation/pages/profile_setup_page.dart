import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/photo_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/auth_onboarding_bloc.dart';
import '../bloc/auth_onboarding_event.dart';
import '../bloc/auth_onboarding_state.dart';

/// Profile setup screen (M3) with 18+ age check, vibes, here-for, and short intro.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _bioController = TextEditingController();
  final _customVibeController = TextEditingController();

  final Set<String> _vibes = {};
  final Set<String> _hereFor = {};
  bool _otherOpen = false;
  String? _photoPath;
  String? _photoStatus;
  DateTime? _dateOfBirth;
  bool _acceptedTerms = true;
  final ImagePicker _picker = ImagePicker();

  static const _presetVibes = [
    'Founder',
    'Creative',
    'Healer',
    'Artist',
    'Tech',
    'Wellness',
    'Investor',
    'Fashion',
    'Foodie',
    'Athlete',
  ];

  static const _hereForOptions = [
    'Coffee',
    'Drinks',
    'Workout',
    'Work',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _customVibeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthOnboardingBloc, AuthOnboardingState>(
      listener: (context, state) {
        if (state is ProfilePhotoUploadedState) {
          setState(() => _photoStatus = state.photoStatus);
        } else if (state is ProfileSetupCompletedState) {
          context.go(AppRoutes.locationPermission);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthOnboardingLoading;
        final error = state is AuthOnboardingError ? state.message : null;

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            child: ResponsiveContainer(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppIconButton(
                    icon: CupertinoIcons.back,
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your profile',
                  style: AppTypography.pageTitle(
                    fontSize: 36,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: isLoading ? null : () => _showPhotoSourceSheet(context),
                        child: Container(
                          width: 108,
                          height: 108,
                          decoration: const BoxDecoration(
                            color: AppColors.creamSecondary,
                            shape: BoxShape.circle,
                          ),
                          child: _photoPath != null
                              ? ClipOval(
                                  child: Image.file(
                                    File(_photoPath!),
                                    fit: BoxFit.cover,
                                    width: 108,
                                    height: 108,
                                  ),
                                )
                              : const Icon(
                                  CupertinoIcons.camera,
                                  size: 32,
                                  color: AppColors.ink,
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _photoStatus != null
                            ? 'Photo status: $_photoStatus'
                            : 'Tap to upload photo (JPEG/PNG/WEBP)',
                        style: AppTypography.body(color: AppColors.mute)
                            .copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: AppTextField(
                        controller: _nameController,
                        hintText: 'First name',
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: AppTextField(
                        controller: _ageController,
                        hintText: 'Age',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDateOfBirth,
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
                          _dateOfBirth == null
                              ? 'Date of birth (18+ required)'
                              : 'DOB: ${_formatDob(_dateOfBirth!)}',
                          style: AppTypography.body(
                            color: _dateOfBirth == null
                                ? AppColors.mute
                                : AppColors.ink,
                          ),
                        ),
                        const Icon(
                          CupertinoIcons.calendar,
                          size: 18,
                          color: AppColors.mute,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Your vibe · up to 3',
                  style: AppTypography.body(color: AppColors.ink)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._presetVibes.map((vibe) {
                      final selected = _vibes.contains(vibe);
                      return AppChip(
                        label: vibe,
                        selected: selected,
                        onTap: () => _toggleVibe(vibe),
                      );
                    }),
                    AppChip(
                      label: 'Other',
                      selected: _otherOpen,
                      onTap: () => setState(() => _otherOpen = !_otherOpen),
                    ),
                  ],
                ),
                if (_otherOpen) ...[
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _customVibeController,
                    hintText: 'Type your title, e.g. Nurse',
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  'Here for',
                  style: AppTypography.body(color: AppColors.ink)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _hereForOptions.map((item) {
                    final selected = _hereFor.contains(item);
                    return AppChip(
                      label: item,
                      selected: selected,
                      onTap: () => setState(() {
                        if (selected) {
                          _hereFor.remove(item);
                        } else {
                          _hereFor.add(item);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(
                  'Short intro',
                  style: AppTypography.body(color: AppColors.ink)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _bioController,
                  hintText: 'Tell people what you are into…',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox.adaptive(
                      value: _acceptedTerms,
                      activeColor: AppColors.green,
                      onChanged: (v) =>
                          setState(() => _acceptedTerms = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        'I accept the Terms of Service and Privacy Policy.',
                        style: AppTypography.body(color: AppColors.mute)
                            .copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    style: AppTypography.body(
                      color: Theme.of(context).colorScheme.error,
                    ).copyWith(fontSize: 14),
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(
                  label: isLoading ? 'Saving…' : 'Save profile',
                  onPressed: isLoading ? null : () => _save(context),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }

  void _toggleVibe(String vibe) {
    setState(() {
      if (_vibes.contains(vibe)) {
        _vibes.remove(vibe);
      } else if (_vibes.length < 3) {
        _vibes.add(vibe);
      }
    });
  }

  Future<void> _showPhotoSourceSheet(BuildContext context) async {
    final bloc = context.read<AuthOnboardingBloc>();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.cream,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(CupertinoIcons.camera, color: AppColors.ink),
              title: Text('Take Photo', style: AppTypography.body()),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(CupertinoIcons.photo, color: AppColors.ink),
              title: Text('Choose from Library', style: AppTypography.body()),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (picked == null || !mounted) return;
    final croppedPath = await cropProfilePhoto(picked.path);
    if (croppedPath == null || !mounted) return;
    setState(() => _photoPath = croppedPath);
    bloc.add(
      ProfilePhotoUploadRequested(
        filePath: croppedPath,
        fileName: picked.name,
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final initial = _dateOfBirth ?? DateTime(now.year - 22, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    var age = now.year - picked.year;
    if (now.month < picked.month ||
        (now.month == picked.month && now.day < picked.day)) {
      age--;
    }
    setState(() {
      _dateOfBirth = picked;
      _ageController.text = '$age';
    });
  }

  String _formatDob(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void _save(BuildContext context) {
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms and Privacy Policy.'),
        ),
      );
      return;
    }
    final parsedAge = int.tryParse(_ageController.text.trim()) ?? 0;
    final combinedVibes = [
      ..._vibes,
      if (_otherOpen && _customVibeController.text.trim().isNotEmpty)
        _customVibeController.text.trim(),
    ].take(3).toList();

    context.read<AuthOnboardingBloc>().add(
          ProfileSetupSaved(
            name: _nameController.text,
            age: parsedAge,
            dateOfBirth:
                _dateOfBirth != null ? _formatDob(_dateOfBirth!) : null,
            vibes: combinedVibes,
            hereFor: _hereFor.toList(),
            bio: _bioController.text,
            acceptedTermsAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }
}
