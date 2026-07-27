import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/design_system/design_system.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilator_form_modal.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';

class InvigilatorProfileScreen extends ConsumerWidget {
  const InvigilatorProfileScreen({super.key, required this.invigilatorId});

  final String invigilatorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;
    final invigilator = ref.watch(invigilatorByIdProvider(invigilatorId));

    return invigilator.when(
      data: (value) {
        if (value == null) {
          return Scaffold(
            backgroundColor: colors.surfaceBackground,
            appBar: AppBar(
              title: const Text('Invigilator'),
              backgroundColor: colors.headerBackground,
              foregroundColor: colors.headerContent,
            ),
            body: const Center(child: Text('Invigilator not found')),
          );
        }
        return _InvigilatorProfile(invigilator: value);
      },
      error: (error, stackTrace) => Scaffold(
        backgroundColor: colors.surfaceBackground,
        appBar: AppBar(
          title: const Text('Invigilator'),
          backgroundColor: colors.headerBackground,
          foregroundColor: colors.headerContent,
        ),
        body: Center(child: Text(error.toString())),
      ),
      loading: () => Scaffold(
        backgroundColor: colors.surfaceBackground,
        appBar: AppBar(
          title: const Text('Invigilator'),
          backgroundColor: colors.headerBackground,
          foregroundColor: colors.headerContent,
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _InvigilatorProfile extends ConsumerWidget {
  const _InvigilatorProfile({required this.invigilator});

  final Invigilator invigilator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return Scaffold(
      backgroundColor: colors.surfaceBackground,
      appBar: AppBar(
        title: Text(invigilator.fullName),
        backgroundColor: colors.headerBackground,
        foregroundColor: colors.headerContent,
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showInvigilatorFormModal(
              context,
              ref,
              invigilator: invigilator,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        children: [
          _HeaderCard(invigilator: invigilator),
          const SizedBox(height: AppSpacing.space4),
          const _StatsRow(),
          const SizedBox(height: AppSpacing.space5),
          Text(
            'Attendance History',
            style: AppTypography.bodyLg.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            'Attendance history will appear here once sessions are recorded',
            style: AppTypography.bodyMd.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.invigilator});

  final Invigilator invigilator;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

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
              invigilator.fullName,
              style: AppTypography.h3.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space3),
            _DesignationBadge(label: _groupLabel(invigilator.designationGroup)),
            const SizedBox(height: AppSpacing.space3),
            Text(
              invigilator.designation,
              style: AppTypography.bodyMd.copyWith(color: colors.textPrimary),
            ),
            if (invigilator.faculty != null) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                invigilator.faculty!,
                style: AppTypography.bodySm.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            Row(
              children: [
                Icon(
                  Icons.fingerprint_outlined,
                  color: colors.brandTertiary,
                  size: AppSpacing.space5,
                ),
                const SizedBox(width: AppSpacing.space2),
                Text(
                  'Not enrolled - V2 feature',
                  style: AppTypography.bodySm.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _groupLabel(String group) {
    return switch (group) {
      seniorMemberGroup => 'Senior Member',
      invigilationAssistantGroup => 'Invigilation Assistant',
      supportStaffGroup => 'Support Staff',
      _ => group,
    };
  }
}

class _DesignationBadge extends StatelessWidget {
  const _DesignationBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.presentTile,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: colors.brandPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _StatTile(label: 'All Time Sessions', value: '0'),
        ),
        SizedBox(width: AppSpacing.space3),
        Expanded(
          child: _StatTile(label: 'This Period', value: '0'),
        ),
        SizedBox(width: AppSpacing.space3),
        Expanded(
          child: _StatTile(label: 'Favourite Venue', value: '-'),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColorScheme>()!;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTypography.h3.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
