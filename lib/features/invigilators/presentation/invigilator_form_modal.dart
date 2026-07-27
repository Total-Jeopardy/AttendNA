import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';

Future<void> showInvigilatorFormModal(
  BuildContext context,
  WidgetRef ref, {
  Invigilator? invigilator,
}) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (context) =>
        _InvigilatorFormModal(ref: ref, invigilator: invigilator),
  );
}

class _InvigilatorFormModal extends StatefulWidget {
  const _InvigilatorFormModal({required this.ref, this.invigilator});

  final WidgetRef ref;
  final Invigilator? invigilator;

  @override
  State<_InvigilatorFormModal> createState() => _InvigilatorFormModalState();
}

class _InvigilatorFormModalState extends State<_InvigilatorFormModal> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _designationController = TextEditingController();
  final TextEditingController _facultyController = TextEditingController();

  String? _designationGroup;
  bool _isSaving = false;

  bool get _isEditing => widget.invigilator != null;

  bool get _canSave {
    return _fullNameController.text.trim().isNotEmpty &&
        _designationGroup != null &&
        !_isSaving;
  }

  @override
  void initState() {
    super.initState();
    final invigilator = widget.invigilator;
    if (invigilator != null) {
      _fullNameController.text = invigilator.fullName;
      _designationController.text = invigilator.designation;
      _designationGroup = invigilator.designationGroup;
      _facultyController.text = invigilator.faculty ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _designationController.dispose();
    _facultyController.dispose();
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
                _isEditing ? 'Edit Invigilator' : 'New Invigilator',
                style: AppTypography.h3.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _designationController,
                decoration: const InputDecoration(labelText: 'Designation'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              DropdownButtonFormField<String>(
                initialValue: _designationGroup,
                decoration: const InputDecoration(
                  labelText: 'Designation Group',
                ),
                items: const [
                  DropdownMenuItem<String>(
                    value: seniorMemberGroup,
                    child: Text('Senior Member'),
                  ),
                  DropdownMenuItem<String>(
                    value: invigilationAssistantGroup,
                    child: Text('Invigilation Assistant'),
                  ),
                  DropdownMenuItem<String>(
                    value: supportStaffGroup,
                    child: Text('Support Staff'),
                  ),
                ],
                onChanged: (value) => setState(() => _designationGroup = value),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _facultyController,
                decoration: const InputDecoration(
                  labelText: 'Faculty',
                  hintText: 'Optional',
                ),
                onChanged: (_) => setState(() {}),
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

  Future<void> _save() async {
    if (!_canSave) {
      return;
    }

    setState(() => _isSaving = true);
    final notifier = widget.ref.read(invigilatorsProvider.notifier);
    final faculty = _facultyController.text.trim().isEmpty
        ? null
        : _facultyController.text.trim();

    if (_isEditing) {
      final existing = widget.invigilator!;
      await notifier.updateInvigilator(
        Invigilator(
          id: existing.id,
          fullName: _fullNameController.text.trim(),
          designation: _designationController.text.trim(),
          designationGroup: _designationGroup!,
          faculty: faculty,
          biometricId: existing.biometricId,
          isActive: existing.isActive,
          createdAt: existing.createdAt,
        ),
      );
    } else {
      await notifier.add(
        _fullNameController.text.trim(),
        _designationController.text.trim(),
        _designationGroup!,
        faculty,
      );
    }

    if (mounted) {
      context.pop();
    }
  }
}
