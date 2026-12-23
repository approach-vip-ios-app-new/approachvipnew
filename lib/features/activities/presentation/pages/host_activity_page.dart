import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:approachable/core/di/injection_container.dart';
import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/core/utils/photo_cropper.dart';
import 'package:approachable/features/activities/data/datasources/activities_remote_datasource.dart';
import 'package:approachable/features/activities/domain/entities/activity_item.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_bloc.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_event.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_state.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/app_text_field.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class HostActivityPage extends StatefulWidget {
  const HostActivityPage({
    super.key,
    this.existingActivityId,
  });

  final String? existingActivityId;

  @override
  State<HostActivityPage> createState() => _HostActivityPageState();
}

class _HostActivityPageState extends State<HostActivityPage> {
  final _titleController = TextEditingController();
  final _areaController = TextEditingController();
  final _addressController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _priceAmountController = TextEditingController();
  final _priceCurrencyController = TextEditingController(text: 'USD');
  final _priceNoteController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  List<({int? id, String name})> _categories = const [
    (id: null, name: 'Hiking'),
    (id: null, name: 'Coffee meetup'),
    (id: null, name: 'Concert / live music'),
    (id: null, name: 'Dinner'),
  ];

  int? _categoryId;
  String _category = 'Hiking';
  DateTime _startsAt = DateTime.now().add(const Duration(days: 2));
  DateTime? _endsAt;
  String? _imagePath;
  bool _seededFromExisting = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    if (!sl.isRegistered<ActivitiesRemoteDataSource>()) return;
    final res = await sl<ActivitiesRemoteDataSource>().getCategories();
    if (!mounted) return;
    res.fold((_) {}, (json) {
      final raw = json['categories'] ?? json['results'];
      if (raw is List && raw.isNotEmpty) {
        final loaded = <({int? id, String name})>[];
        for (final item in raw) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] ?? '').toString().trim();
            final id = (item['id'] as num?)?.toInt();
            if (name.isNotEmpty) {
              loaded.add((id: id, name: name));
            }
          }
        }
        if (loaded.isNotEmpty) {
          setState(() {
            _categories = loaded;
            final match = loaded.where((c) => c.name == _category);
            if (match.isNotEmpty) {
              _categoryId = match.first.id;
            } else {
              _category = loaded.first.name;
              _categoryId = loaded.first.id;
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _priceAmountController.dispose();
    _priceCurrencyController.dispose();
    _priceNoteController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _seedIfNeeded(ActivityItem activity) {
    if (_seededFromExisting) return;
    _seededFromExisting = true;
    _titleController.text = activity.title;
    _areaController.text = activity.area;
    _addressController.text = activity.secretAddress;
    _descriptionController.text = activity.description;
    if (_categories.any((c) => c.name == activity.category)) {
      _category = activity.category;
      _categoryId =
          _categories.firstWhere((c) => c.name == activity.category).id;
    }
    _startsAt = activity.startsAt;
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (picked == null || !mounted) return;
    final croppedPath = await cropProfilePhoto(picked.path);
    if (croppedPath == null || !mounted) return;
    setState(() => _imagePath = croppedPath);
  }

  Future<void> _pickEndDateTime() async {
    final initial = _endsAt ?? _startsAt.add(const Duration(hours: 2));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _startsAt,
      lastDate: _startsAt.add(const Duration(days: 7)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _endsAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _startsAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    final title = _titleController.text.trim();
    final venue = _areaController.text.trim();
    final address = _addressController.text.trim();
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    if (title.isEmpty || venue.isEmpty || lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill in title, venue / place, latitude, and longitude.',
          ),
        ),
      );
      return;
    }

    context.read<ActivitiesBloc>().add(
          ActivityHosted(
            existingId: widget.existingActivityId,
            title: title,
            category: _category,
            categoryId: _categoryId,
            city: venue,
            area: venue,
            startsAt: _startsAt,
            endsAt: _endsAt,
            description: _descriptionController.text.trim(),
            capacity: 10,
            requiresApproval: false,
            secretAddress: address,
            lat: lat,
            lng: lng,
            priceAmount: _priceAmountController.text.trim(),
            priceCurrency: _priceCurrencyController.text.trim(),
            priceNote: _priceNoteController.text.trim(),
            imagePath: _imagePath,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingActivityId != null;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: BlocConsumer<ActivitiesBloc, ActivitiesState>(
            listener: (context, state) {
              if (state is ActivitiesError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              } else if (state is ActivityHostSaved) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEdit ? 'Event updated' : 'Activity posted',
                    ),
                  ),
                );
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.activities);
                }
              }
            },
            builder: (context, state) {
              if (isEdit && state is ActivityDetailLoaded) {
                _seedIfNeeded(state.activity);
              }

              final isSaving = state is ActivitiesLoading && _seededFromExisting;
              final dateLabel =
                  '${_startsAt.day.toString().padLeft(2, '0')}-${_startsAt.month.toString().padLeft(2, '0')}-${_startsAt.year} · ${_startsAt.hour.toString().padLeft(2, '0')}:${_startsAt.minute.toString().padLeft(2, '0')}';

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppIconButton(
                      icon: CupertinoIcons.back,
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.activities);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isEdit ? 'Edit event' : 'Host an activity',
                    style: AppTypography.pageTitle(fontSize: 32),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      height: 140,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.creamSecondary,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: _imagePath != null
                          ? Image.file(
                              File(_imagePath!),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : const Center(
                              child: Icon(
                                CupertinoIcons.camera,
                                size: 28,
                                color: AppColors.mute,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel('Title'),
                  AppTextField(
                    controller: _titleController,
                    hintText: 'Sunday hike',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Category'),
                  _DropdownField(
                    value: _category,
                    items: _categories.map((c) => c.name).toList(),
                    onChanged: (v) {
                      final match = _categories.firstWhere(
                        (c) => c.name == v,
                        orElse: () => (id: null, name: v),
                      );
                      setState(() {
                        _category = v;
                        _categoryId = match.id;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Start date and time'),
                  InkWell(
                    onTap: _pickDateTime,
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
                            dateLabel,
                            style: AppTypography.body(color: AppColors.ink),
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
                  const SizedBox(height: 14),
                  _FieldLabel('End date and time (optional)'),
                  InkWell(
                    onTap: _pickEndDateTime,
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
                            _endsAt == null
                                ? 'Select end date & time'
                                : '${_endsAt!.day.toString().padLeft(2, '0')}-${_endsAt!.month.toString().padLeft(2, '0')}-${_endsAt!.year} · ${_endsAt!.hour.toString().padLeft(2, '0')}:${_endsAt!.minute.toString().padLeft(2, '0')}',
                            style: AppTypography.body(
                              color: _endsAt == null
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
                  const SizedBox(height: 14),
                  _FieldLabel('Venue / place'),
                  AppTextField(
                    controller: _areaController,
                    hintText: 'Ridge Trailhead',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Address (optional)'),
                  AppTextField(
                    controller: _addressController,
                    hintText: 'Trail Rd, Bengaluru',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Latitude'),
                            AppTextField(
                              controller: _latController,
                              hintText: 'e.g. 12.971599',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                signed: true,
                                decimal: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Longitude'),
                            AppTextField(
                              controller: _lngController,
                              hintText: 'e.g. 77.594566',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                signed: true,
                                decimal: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Price (optional)'),
                            AppTextField(
                              controller: _priceAmountController,
                              hintText: '10.00',
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel('Currency'),
                            AppTextField(
                              controller: _priceCurrencyController,
                              hintText: 'USD',
                              textCapitalization: TextCapitalization.characters,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Price note (optional)'),
                  AppTextField(
                    controller: _priceNoteController,
                    hintText: 'Free or From \$10',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Description'),
                  AppTextField(
                    controller: _descriptionController,
                    hintText: 'What to expect...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: isSaving
                        ? 'Saving...'
                        : (isEdit ? 'Save changes' : 'Post activity'),
                    onPressed: isSaving ? null : _submit,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppTypography.body(color: AppColors.ink)
            .copyWith(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: AppTypography.body(color: AppColors.ink),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
