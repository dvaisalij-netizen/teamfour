import 'package:flutter/material.dart';
import '../core/constants/safety_constants.dart';

enum SafetyMarkerType {
  exit,
  staircase,
  extinguisher,
  firstAid,
  fireAlarm,
  assemblyPoint,
}

extension SafetyMarkerTypeX on SafetyMarkerType {
  String get label {
    switch (this) {
      case SafetyMarkerType.exit:
        return 'Emergency Exit';
      case SafetyMarkerType.staircase:
        return 'Staircase';
      case SafetyMarkerType.extinguisher:
        return 'Fire Extinguisher';
      case SafetyMarkerType.firstAid:
        return 'First Aid Kit';
      case SafetyMarkerType.fireAlarm:
        return 'Fire Alarm';
      case SafetyMarkerType.assemblyPoint:
        return 'Assembly Point';
    }
  }

  String get shortLabel {
    switch (this) {
      case SafetyMarkerType.exit:
        return 'EXIT';
      case SafetyMarkerType.staircase:
        return 'STAIR';
      case SafetyMarkerType.extinguisher:
        return 'EXT';
      case SafetyMarkerType.firstAid:
        return 'AID';
      case SafetyMarkerType.fireAlarm:
        return 'ALM';
      case SafetyMarkerType.assemblyPoint:
        return 'ASM';
    }
  }

  IconData get icon {
    switch (this) {
      case SafetyMarkerType.exit:
        return Icons.exit_to_app_rounded;
      case SafetyMarkerType.staircase:
        return Icons.stairs_rounded;
      case SafetyMarkerType.extinguisher:
        return Icons.local_fire_department_rounded;
      case SafetyMarkerType.firstAid:
        return Icons.medical_services_rounded;
      case SafetyMarkerType.fireAlarm:
        return Icons.notifications_active_rounded;
      case SafetyMarkerType.assemblyPoint:
        return Icons.groups_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SafetyMarkerType.exit:
        return AppColors.safeGreen;
      case SafetyMarkerType.staircase:
        return AppColors.purpleStairs;
      case SafetyMarkerType.extinguisher:
        return AppColors.emergencyRed;
      case SafetyMarkerType.firstAid:
        return AppColors.primaryBlue;
      case SafetyMarkerType.fireAlarm:
        return AppColors.warningAmber;
      case SafetyMarkerType.assemblyPoint:
        return AppColors.tealAccessible;
    }
  }
}

class SafetyMarker {
  final String id;
  final SafetyMarkerType type;
  final String label;
  final double x; // Normalized 0..1000
  final double y; // Normalized 0..680
  final bool accessible;
  final bool verified;
  final bool blocked;
  final String notes;

  const SafetyMarker({
    required this.id,
    required this.type,
    required this.label,
    required this.x,
    required this.y,
    this.accessible = true,
    this.verified = true,
    this.blocked = false,
    this.notes = '',
  });

  SafetyMarker copyWith({
    String? id,
    SafetyMarkerType? type,
    String? label,
    double? x,
    double? y,
    bool? accessible,
    bool? verified,
    bool? blocked,
    String? notes,
  }) {
    return SafetyMarker(
      id: id ?? this.id,
      type: type ?? this.type,
      label: label ?? this.label,
      x: x ?? this.x,
      y: y ?? this.y,
      accessible: accessible ?? this.accessible,
      verified: verified ?? this.verified,
      blocked: blocked ?? this.blocked,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'label': label,
        'x': x,
        'y': y,
        'accessible': accessible,
        'verified': verified,
        'blocked': blocked,
        'notes': notes,
      };

  factory SafetyMarker.fromJson(Map<String, dynamic> json) => SafetyMarker(
        id: json['id'] as String? ?? '',
        type: SafetyMarkerType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => SafetyMarkerType.exit,
        ),
        label: json['label'] as String? ?? 'Marker',
        x: (json['x'] as num?)?.toDouble() ?? 100,
        y: (json['y'] as num?)?.toDouble() ?? 100,
        accessible: json['accessible'] as bool? ?? true,
        verified: json['verified'] as bool? ?? true,
        blocked: json['blocked'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
      );
}
