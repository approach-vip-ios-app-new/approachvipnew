import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/utils/photo_cropper.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../../auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../domain/entities/member_profile.dart';

/// Pre-filled Edit Profile sheet backed by `PATCH me/profile/` and `POST me/photo/`.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.profile,
  });

  final MemberProfile profile;

  static Future<bool?> show(BuildContext context, MemberProfile profile) {
    return showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (_) => EditProfileSheet(profile: profile),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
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

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final Set<String> _vibes;
  final Set<String> _hereFor = {};
  final ImagePicker _picker = ImagePicker();

  String? _newPhotoPath;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _bioController = TextEditingController(text: widget.profile.bio);
    _vibes = {...widget.profile.vibes};
    _loadHereFor();
  }

  Future<void> _loadHereFor() async {
    if (sl<AppConfig>().useMockData) return;
    final res = await sl<AuthOnboardingRemoteDataSource>().getMe();
    if (!mounted) return;
    res.fold((_) {}, (me) {
      setState(() {
        _hereFor
          ..clear()
          ..addAll(me.hereFor);
        if (_bioController.text.isEmpty && me.bio.isNotEmpty) {
          _bioController.text = me.bio;
        }
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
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
    setState(() => _newPhotoPath = croppedPath);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter your name.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    if (!sl<AppConfig>().useMockData) {
      if (_newPhotoPath != null) {
        final photoRes =
            await sl<AuthOnboardingRemoteDataSource>().uploadProfilePhoto(
          filePath: _newPhotoPath!,
        );
        if (!mounted) return;
        final photoFailed = photoRes.fold((f) => f.message, (_) => null);
        if (photoFailed != null) {
          setState(() {
            _saving = false;
            _error = photoFailed;
          });
          return;
        }
      }

      final res = await sl<ProfileRemoteDataSource>().editProfile(
        name: name,
        vibes: _vibes.toList(),
        hereFor: _hereFor.toList(),
        bio: _bioController.text.trim(),
      );
      if (!mounted) return;
      res.fold(
        (failure) => setState(() {
          _saving = false;
          _error = failure.message;
        }),
        (_) => Navigator.pop(context, true),
      );
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            4,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit profile',
                  style: AppTypography.pageTitle(
                    fontSize: 28,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: _saving ? null : _pickPhoto,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        _newPhotoPath != null
                            ? ClipOval(
                                child: Image.file(
                                  File(_newPhotoPath!),
                                  width: 88,
                                  height: 88,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : AppAvatar(
                                initials: widget.profile.initials,
                                imageUrl: widget.profile.imageUrl,
                                size: 88,
                                borderWidth: 2,
                              ),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.ink,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.camera_fill,
                            size: 14,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Name',
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                Text(
                  'Your vibe · up to 3',
                  style: AppTypography.body(color: AppColors.ink)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final vibe in _presetVibes)
                      AppChip(
                        label: vibe,
                        selected: _vibes.contains(vibe),
                        onTap: () => setState(() {
                          if (_vibes.contains(vibe)) {
                            _vibes.remove(vibe);
                          } else if (_vibes.length < 3) {
                            _vibes.add(vibe);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Here for',
                  style: AppTypography.body(color: AppColors.ink)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in _hereForOptions)
                      AppChip(
                        label: item,
                        selected: _hereFor.contains(item),
                        onTap: () => setState(() {
                          if (_hereFor.contains(item)) {
                            _hereFor.remove(item);
                          } else {
                            _hereFor.add(item);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _bioController,
                  hintText: 'Short intro…',
                  maxLines: 3,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: AppTypography.body(
                      color: Theme.of(context).colorScheme.error,
                    ).copyWith(fontSize: 13),
                  ),
                ],
                const SizedBox(height: 20),
                AppButton(
                  label: _saving ? 'Saving…' : 'Save changes',
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
