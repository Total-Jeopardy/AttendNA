import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/core/services/device_identity_provider.dart';
import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';

part 'take_attendance_notifier.dart';

class TakeAttendanceState {
  const TakeAttendanceState({
    this.venueId,
    this.venueName,
    required this.date,
    required this.slot,
    required this.predictedSlot,
    required this.allInvigilators,
    required this.tier1,
    required this.tier2,
    required this.tier3,
    required this.markedIds,
    required this.searchQuery,
    required this.isSaving,
    required this.isSaved,
    this.savedSessionId,
    this.error,
  });

  final String? venueId;
  final String? venueName;
  final DateTime date;
  final String slot;
  final String predictedSlot;
  final List<Invigilator> allInvigilators;
  final List<Invigilator> tier1;
  final List<Invigilator> tier2;
  final List<Invigilator> tier3;
  final Set<String> markedIds;
  final String searchQuery;
  final bool isSaving;
  final bool isSaved;
  final String? savedSessionId;
  final String? error;

  TakeAttendanceState copyWith({
    String? venueId,
    String? venueName,
    DateTime? date,
    String? slot,
    String? predictedSlot,
    List<Invigilator>? allInvigilators,
    List<Invigilator>? tier1,
    List<Invigilator>? tier2,
    List<Invigilator>? tier3,
    Set<String>? markedIds,
    String? searchQuery,
    bool? isSaving,
    bool? isSaved,
    String? savedSessionId,
    String? error,
    bool clearVenue = false,
    bool clearError = false,
    bool clearSavedSessionId = false,
  }) {
    return TakeAttendanceState(
      venueId: clearVenue ? null : (venueId ?? this.venueId),
      venueName: clearVenue ? null : (venueName ?? this.venueName),
      date: date ?? this.date,
      slot: slot ?? this.slot,
      predictedSlot: predictedSlot ?? this.predictedSlot,
      allInvigilators: allInvigilators ?? this.allInvigilators,
      tier1: tier1 ?? this.tier1,
      tier2: tier2 ?? this.tier2,
      tier3: tier3 ?? this.tier3,
      markedIds: markedIds ?? this.markedIds,
      searchQuery: searchQuery ?? this.searchQuery,
      isSaving: isSaving ?? this.isSaving,
      isSaved: isSaved ?? this.isSaved,
      savedSessionId: clearSavedSessionId
          ? null
          : (savedSessionId ?? this.savedSessionId),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final takeAttendanceProvider =
    AsyncNotifierProvider.autoDispose<TakeAttendanceNotifier, TakeAttendanceState>(
      TakeAttendanceNotifier.new,
    );
