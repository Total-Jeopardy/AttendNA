// The `audit-screenshots` Supabase Storage bucket must be created manually in the
// Supabase dashboard (and configured with appropriate policies) before the
// edit/audit screenshot upload flow will succeed end-to-end.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/core/services/device_identity_provider.dart';
import 'package:invigil_app/core/services/supabase_service.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';
import 'package:invigil_app/features/sessions/data/attendance_record_model.dart';
import 'package:invigil_app/features/sessions/data/audit_log_model.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import 'package:uuid/uuid.dart';

Future<void> showEditAttendanceModalRemove(
  BuildContext context, {
  required AttendanceRecord record,
  required String invigilatorName,
  required String sessionId,
  required String venueId,
  required VoidCallback onDone,
}) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (ctx) => _EditAttendanceModal(
      mode: _EditMode.remove,
      record: record,
      invigilatorName: invigilatorName,
      sessionId: sessionId,
      venueId: venueId,
      onDone: onDone,
    ),
  );
}

Future<void> showEditAttendanceModalAdd(
  BuildContext context, {
  required String sessionId,
  required String venueId,
  required VoidCallback onDone,
}) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (ctx) => _EditAttendanceModal(
      mode: _EditMode.add,
      record: null,
      invigilatorName: null,
      sessionId: sessionId,
      venueId: venueId,
      onDone: onDone,
    ),
  );
}

enum _EditMode { remove, add }

class _EditAttendanceModal extends ConsumerStatefulWidget {
  const _EditAttendanceModal({
    required this.mode,
    required this.record,
    required this.invigilatorName,
    required this.sessionId,
    required this.venueId,
    required this.onDone,
  });

  final _EditMode mode;
  final AttendanceRecord? record;
  final String? invigilatorName;
  final String sessionId;
  final String venueId;
  final VoidCallback onDone;

  @override
  ConsumerState<_EditAttendanceModal> createState() => _EditAttendanceModalState();
}

class _EditAttendanceModalState extends ConsumerState<_EditAttendanceModal> {
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  Invigilator? _pickedInvigilator;
  XFile? _image;
  Uint8List? _thumbBytes;
  bool _isSaving = false;
  String? _uploadError;

  bool get _canSave {
    return _reasonController.text.trim().length >= 10 &&
        _image != null &&
        !_isSaving &&
        (widget.mode == _EditMode.remove || _pickedInvigilator != null);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final reasonLen = _reasonController.text.trim().length;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.mode == _EditMode.remove
                    ? 'Remove attendance'
                    : 'Add missed invigilator',
                style: AppTypography.h3.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space4),
              if (widget.mode == _EditMode.remove)
                Text(
                  widget.invigilatorName ?? '',
                  style: AppTypography.bodyLg.copyWith(color: colors.textPrimary),
                ),
              if (widget.mode == _EditMode.add) ...[
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search invigilator',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.space3),
                SizedBox(
                  height: 200,
                  child: _AddPickerList(
                    query: _searchController.text,
                    sessionId: widget.sessionId,
                    onPick: (inv) => setState(() => _pickedInvigilator = inv),
                    selected: _pickedInvigilator,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.space4),
              TextField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: 'Reason',
                  alignLabelWithHint: true,
                  counterText: '$reasonLen / 10 min',
                ),
                minLines: 3,
                maxLines: 6,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.space4),
              if (_thumbBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Image.memory(
                    _thumbBytes!,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              if (_uploadError != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.space2),
                  child: Text(
                    _uploadError!,
                    style: AppTypography.bodySm.copyWith(color: colors.semanticError),
                  ),
                ),
              const SizedBox(height: AppSpacing.space3),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Screenshot (required)'),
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

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _image = file;
      _thumbBytes = bytes;
      _uploadError = null;
    });
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _isSaving = true;
      _uploadError = null;
    });

    final deviceId = await ref.read(deviceIdProvider.future);
    final path = '${widget.sessionId}/${const Uuid().v4()}.jpg';

    final supabase = SupabaseService.clientOrNull;
    if (supabase == null) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _uploadError =
              'Supabase is not configured; cannot upload screenshot.';
        });
      }
      return;
    }

    try {
      final bytes = await _image!.readAsBytes();
      await supabase.storage.from('audit-screenshots').uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _uploadError = 'Upload failed: $e';
        });
      }
      return;
    }

    final publicUrl = supabase.storage
        .from('audit-screenshots')
        .getPublicUrl(path);

    final sessionRepo = ref.read(sessionRepositoryProvider);
    final auditId = const Uuid().v4();
    final newRecId = const Uuid().v4();
    final reason = _reasonController.text.trim();

    try {
      if (widget.mode == _EditMode.remove) {
        final orig = widget.record!;
        await sessionRepo.applyRemoveCorrection(
          originalPresent: orig,
          replacementRecordId: newRecId,
          deviceId: deviceId,
          auditLog: AuditLog(
            id: auditId,
            attendanceRecordId: newRecId,
            action: 'removed',
            reason: reason,
            screenshotUrl: publicUrl,
            editedByDevice: deviceId,
            editedAt: DateTime.now(),
          ),
          venueId: widget.venueId,
        );
      } else {
        final inv = _pickedInvigilator!;
        await sessionRepo.applyAddCorrection(
          newRecordId: newRecId,
          sessionId: widget.sessionId,
          invigilatorId: inv.id,
          deviceId: deviceId,
          auditLog: AuditLog(
            id: auditId,
            attendanceRecordId: newRecId,
            action: 'added',
            reason: reason,
            screenshotUrl: publicUrl,
            editedByDevice: deviceId,
            editedAt: DateTime.now(),
          ),
          venueId: widget.venueId,
        );
      }

      widget.onDone();
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _uploadError = e.toString();
        });
      }
    }
  }
}

class _AddPickerList extends ConsumerWidget {
  const _AddPickerList({
    required this.query,
    required this.sessionId,
    required this.onPick,
    required this.selected,
  });

  final String query;
  final String sessionId;
  final ValueChanged<Invigilator> onPick;
  final Invigilator? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return FutureBuilder<List<Invigilator>>(
      key: ValueKey<String>('$sessionId-$query'),
      future: _loadCandidates(ref),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return Center(
            child: Text(
              'No invigilators available',
              style: AppTypography.bodySm.copyWith(color: colors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final inv = list[i];
            final isSel = selected?.id == inv.id;
            return ListTile(
              selected: isSel,
              title: Text(inv.fullName),
              subtitle: Text(inv.designation),
              onTap: () => onPick(inv),
            );
          },
        );
      },
    );
  }

  Future<List<Invigilator>> _loadCandidates(WidgetRef ref) async {
    final sessionRepo = ref.read(sessionRepositoryProvider);
    final invRepo = ref.read(invigilatorRepositoryProvider);
    final present = await sessionRepo.getForSession(sessionId);
    final presentIds = present.map((e) => e.invigilatorId).toSet();
    final all = await invRepo.getAll();
    var candidates = all.where((i) => !presentIds.contains(i.id)).toList();
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      candidates = candidates
          .where((i) => i.fullName.toLowerCase().contains(q))
          .toList();
    }
    candidates.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );
    return candidates;
  }
}
