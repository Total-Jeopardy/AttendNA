import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';
import 'package:invigil_app/features/sessions/data/session_model.dart';
import 'package:invigil_app/features/sessions/domain/session_detail_state.dart';
import 'package:invigil_app/features/sessions/presentation/edit_attendance_modal.dart';
import 'package:invigil_app/features/sessions/presentation/session_detail_providers.dart';

const _designationOrder = [
  seniorMemberGroup,
  invigilationAssistantGroup,
  supportStaffGroup,
];

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final async = ref.watch(sessionDetailProvider(sessionId));

    return async.when(
      data: (detail) => _SessionDetailBody(
        sessionId: sessionId,
        detail: detail,
      ),
      error: (e, _) => Scaffold(
        backgroundColor: colors.surfaceBackground,
        appBar: AppBar(
          backgroundColor: colors.headerBackground,
          foregroundColor: colors.headerContent,
          title: const Text('Session'),
        ),
        body: Center(child: Text(e.toString())),
      ),
      loading: () => Scaffold(
        backgroundColor: colors.surfaceBackground,
        appBar: AppBar(
          backgroundColor: colors.headerBackground,
          foregroundColor: colors.headerContent,
          title: const Text('Session'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _SessionDetailBody extends ConsumerWidget {
  const _SessionDetailBody({
    required this.sessionId,
    required this.detail,
  });

  final String sessionId;
  final SessionDetailState detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final s = detail.session;
    final grouped = <String, List<SessionPresentRow>>{};
    for (final row in detail.presentRows) {
      final g = row.invigilator.designationGroup;
      grouped.putIfAbsent(g, () => []).add(row);
    }

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        title: Text(
          '${detail.venueName} · ${_fmt(s.date)}',
          style: AppTypography.bodyMd.copyWith(color: colors.headerContent),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        children: [
          _HeaderCard(detail: detail, colors: colors),
          const SizedBox(height: AppSpacing.space4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.presentTile,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space2,
              ),
              child: Text(
                '${detail.presentCount} invigilators present',
                style: AppTypography.bodyMd.copyWith(
                  color: colors.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
          for (final key in _designationOrder) ...[
            if ((grouped[key] ?? []).isNotEmpty) ...[
              Text(
                _groupTitle(key),
                style: AppTypography.bodyMd.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              ...grouped[key]!.map(
                (row) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                  child: _PresentTile(
                    row: row,
                    sessionId: sessionId,
                    venueId: s.venueId,
                    onEdited: () => ref
                        .read(sessionDetailProvider(sessionId).notifier)
                        .refresh(),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.space4),
          OutlinedButton.icon(
            onPressed: () => showEditAttendanceModalAdd(
              context,
              sessionId: sessionId,
              venueId: s.venueId,
              onDone: () => ref
                  .read(sessionDetailProvider(sessionId).notifier)
                  .refresh(),
            ),
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Add missed invigilator'),
          ),
          if (detail.auditLogs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space6),
            Text(
              'Audit trail',
              style: AppTypography.bodyLg.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            ...detail.auditLogs.map(
              (log) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(log.action, style: AppTypography.bodyMd),
                subtitle: Text(
                  log.reason,
                  style: AppTypography.bodySm.copyWith(color: colors.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _groupTitle(String g) => switch (g) {
    seniorMemberGroup => 'Senior Members',
    invigilationAssistantGroup => 'Invigilation Assistants',
    supportStaffGroup => 'Support Staff',
    _ => g,
  };

  String _fmt(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.detail, required this.colors});

  final SessionDetailState detail;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final s = detail.session;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.venueName,
              style: AppTypography.h3.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              _fmt(s.date),
              style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.space3),
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.brandSecondary.withValues(alpha: AppOpacity.selectionFill),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space3,
                      vertical: AppSpacing.space1,
                    ),
                    child: Text(
                      s.slotLabel,
                      style: AppTypography.caption.copyWith(
                        color: colors.brandSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              'Recorder: ${s.recordedByDevice}',
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
                fontFamily: 'monospace',
              ),
            ),
            if (s.savedAt != null)
              Text(
                'Saved: ${_fmtDt(s.savedAt!)}',
                style: AppTypography.caption.copyWith(color: colors.textSecondary),
              ),
            const SizedBox(height: AppSpacing.space2),
            Row(
              children: [
                Text('Sync: ', style: AppTypography.caption.copyWith(color: colors.textSecondary)),
                _SyncLabel(session: s, colors: colors),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  String _fmtDt(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _SyncLabel extends StatelessWidget {
  const _SyncLabel({required this.session, required this.colors});

  final Session session;
  final AppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    if (session.syncedAt != null) {
      return Text(
        'Synced',
        style: AppTypography.caption.copyWith(color: colors.syncSynced),
      );
    }
    if (session.savedAt != null) {
      return Text(
        'Pending',
        style: AppTypography.caption.copyWith(color: colors.syncPending),
      );
    }
    return Text(
      'Draft',
      style: AppTypography.caption.copyWith(color: colors.textDisabled),
    );
  }
}

class _PresentTile extends StatelessWidget {
  const _PresentTile({
    required this.row,
    required this.sessionId,
    required this.venueId,
    required this.onEdited,
  });

  final SessionPresentRow row;
  final String sessionId;
  final String venueId;
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    return Material(
      color: colors.surfaceCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(color: colors.borderSubtle),
        ),
        title: Text(
          row.invigilator.fullName,
          style: AppTypography.bodyLg.copyWith(color: colors.textPrimary),
        ),
        subtitle: Text(
          row.invigilator.designation,
          style: AppTypography.bodySm.copyWith(color: colors.textSecondary),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => showEditAttendanceModalRemove(
            context,
            record: row.record,
            invigilatorName: row.invigilator.fullName,
            sessionId: sessionId,
            venueId: venueId,
            onDone: onEdited,
          ),
        ),
      ),
    );
  }
}
