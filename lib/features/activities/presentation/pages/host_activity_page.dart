import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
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
  final _notesController = TextEditingController();
  final _capacityController = TextEditingController(text: '10');
  final _descriptionController = TextEditingController();

  static const _cities = [
    'Los Angeles',
    'Washington, DC',
    'New York',
    'Miami',
    'Houston',
    'Charlotte',
  ];

  static const _categories = [
    'Free activities',
    'Live Music',
    'Social',
    'Fitness',
    'Food & Drink',
  ];

  String _city = _cities.first;
  String _category = _categories.first;
  bool _requiresApproval = true;
  DateTime _startsAt = DateTime.now().add(const Duration(days: 2));
  bool _seededFromExisting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _capacityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _seedIfNeeded(ActivityItem activity) {
    if (_seededFromExisting) return;
    _seededFromExisting = true;
    _titleController.text = activity.title;
    _areaController.text = activity.area;
    _addressController.text = activity.secretAddress;
    _notesController.text = activity.hostNotes;
    _capacityController.text = '${activity.capacity}';
    _descriptionController.text = activity.description;
    if (_cities.contains(activity.city)) _city = activity.city;
    if (_categories.contains(activity.category)) _category = activity.category;
    _requiresApproval = activity.requiresApproval;
    _startsAt = activity.startsAt;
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
    final area = _areaController.text.trim();
    final address = _addressController.text.trim();
    if (title.isEmpty || area.isEmpty || address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in title, area, and exact address.'),
        ),
      );
      return;
    }

    final capacity = int.tryParse(_capacityController.text.trim()) ?? 10;
    context.read<ActivitiesBloc>().add(
          ActivityHosted(
            existingId: widget.existingActivityId,
            title: title,
            category: _category,
            city: _city,
            area: area,
            startsAt: _startsAt,
            description: _descriptionController.text.trim(),
            capacity: capacity.clamp(1, 1000),
            requiresApproval: _requiresApproval,
            secretAddress: address,
            hostNotes: _notesController.text.trim(),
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
              if (state is ActivityHostSaved) {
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
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.creamSecondary,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Center(
                      child: Icon(
                        CupertinoIcons.camera,
                        size: 28,
                        color: AppColors.mute,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel('Title'),
                  AppTextField(
                    controller: _titleController,
                    hintText: 'Sunset Jazz at the Courtyard',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Date and time'),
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
                  _FieldLabel('City'),
                  _DropdownField(
                    value: _city,
                    items: _cities,
                    onChanged: (v) => setState(() => _city = v),
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('General area'),
                  AppTextField(
                    controller: _areaController,
                    hintText: 'Silver Lake',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Exact address · approved guests only'),
                  AppTextField(
                    controller: _addressController,
                    hintText: '3612 Sunset Blvd',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Host notes'),
                  AppTextField(
                    controller: _notesController,
                    hintText: 'How to find the group',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Capacity'),
                  AppTextField(
                    controller: _capacityController,
                    keyboardType: TextInputType.number,
                    hintText: '10',
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel('Category'),
                  _DropdownField(
                    value: _category,
                    items: _categories,
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Approve each guest',
                        style: AppTypography.body(color: AppColors.ink),
                      ),
                      Switch.adaptive(
                        value: _requiresApproval,
                        activeTrackColor: AppColors.green,
                        onChanged: (val) =>
                            setState(() => _requiresApproval = val),
                      ),
                    ],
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
