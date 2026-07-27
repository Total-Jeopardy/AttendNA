import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invigil_app/core/database/seed_data.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

Future<void> showVenueFormModal(BuildContext context, WidgetRef ref) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (context) => _VenueFormModal(ref: ref),
  );
}

class _VenueFormModal extends StatefulWidget {
  const _VenueFormModal({required this.ref});

  final WidgetRef ref;

  @override
  State<_VenueFormModal> createState() => _VenueFormModalState();
}

class _VenueFormModalState extends State<_VenueFormModal> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _blockController = TextEditingController();

  String? _campus;
  bool _isSaving = false;

  bool get _canSave {
    return _nameController.text.trim().isNotEmpty &&
        _campus != null &&
        !_isSaving;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _blockController.dispose();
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
                'New Venue',
                style: AppTypography.h3.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Venue Name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _blockController,
                decoration: const InputDecoration(
                  labelText: 'Block',
                  hintText: 'Optional',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              DropdownButtonFormField<String>(
                initialValue: _campus,
                decoration: const InputDecoration(labelText: 'Campus'),
                items: [
                  DropdownMenuItem(value: mainCampus, child: Text(mainCampus)),
                  DropdownMenuItem(value: abekaCampus, child: Text(abekaCampus)),
                ],
                onChanged: (value) => setState(() => _campus = value),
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
    if (!_canSave) return;
    setState(() => _isSaving = true);
    final block = _blockController.text.trim();
    await widget.ref.read(venuesProvider.notifier).add(
      _nameController.text.trim(),
      block.isEmpty ? null : block,
      _campus!,
    );
    if (mounted) context.pop();
  }
}
