import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';

Future<void> showExamPeriodFormModal(BuildContext context, WidgetRef ref) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (context) => _ExamPeriodFormModal(ref: ref),
  );
}

class _ExamPeriodFormModal extends StatefulWidget {
  const _ExamPeriodFormModal({required this.ref});

  final WidgetRef ref;

  @override
  State<_ExamPeriodFormModal> createState() => _ExamPeriodFormModalState();
}

class _ExamPeriodFormModalState extends State<_ExamPeriodFormModal> {
  static const List<String> _semesters = [
    'Semester 1',
    'Semester 2',
    'Resit',
    'Special',
  ];

  final TextEditingController _academicYearController = TextEditingController();

  String? _semester;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSaving = false;

  bool get _canSave {
    final hasAcademicYear = _academicYearController.text.trim().isNotEmpty;
    final validDates =
        _startDate != null &&
        _endDate != null &&
        _endDate!.isAfter(_startDate!);
    return hasAcademicYear && _semester != null && validDates && !_isSaving;
  }

  String get _namePreview {
    final academicYear = _academicYearController.text.trim();
    if (academicYear.isEmpty || _semester == null) {
      return 'Name preview';
    }
    return '$academicYear $_semester';
  }

  @override
  void dispose() {
    _academicYearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space4,
          AppSpacing.space4,
          viewInsets.bottom + AppSpacing.space4,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Exam Period',
                style: AppTypography.h3.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _academicYearController,
                decoration: const InputDecoration(
                  labelText: 'Academic Year',
                  hintText: '2025/2026',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              DropdownButtonFormField<String>(
                initialValue: _semester,
                decoration: const InputDecoration(labelText: 'Semester'),
                items: _semesters
                    .map(
                      (semester) => DropdownMenuItem<String>(
                        value: semester,
                        child: Text(semester),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) => setState(() => _semester = value),
              ),
              const SizedBox(height: AppSpacing.space4),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: 'Start Date',
                      value: _startDate,
                      onTap: () => _pickDate(isStart: true),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: _DateField(
                      label: 'End Date',
                      value: _endDate,
                      onTap: () => _pickDate(isStart: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space4),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceInput,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: colors.brandTertiary),
                      const SizedBox(width: AppSpacing.space2),
                      Expanded(
                        child: Text(
                          _namePreview,
                          style: AppTypography.bodySm.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space5),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSave ? _save : null,
                  child: Text(_isSaving ? 'Saving...' : 'Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart
        ? _startDate ?? now
        : _endDate ?? _startDate ?? now;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _startDate = pickedDate;
        if (_endDate != null && !_endDate!.isAfter(pickedDate)) {
          _endDate = null;
        }
      } else {
        _endDate = pickedDate;
      }
    });
  }

  Future<void> _save() async {
    if (!_canSave) {
      return;
    }

    setState(() => _isSaving = true);
    await widget.ref
        .read(examPeriodsProvider.notifier)
        .create(
          _academicYearController.text.trim(),
          _semester!,
          _startDate!,
          _endDate!,
        );

    if (mounted) {
      context.pop();
    }
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          value == null ? 'Select' : _formatDate(value!),
          style: AppTypography.bodyMd.copyWith(color: colors.textPrimary),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
