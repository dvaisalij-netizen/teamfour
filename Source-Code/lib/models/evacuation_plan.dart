import 'evacuation_route.dart';

enum PlanApprovalStatus { draft, approved }

class EvacuationPlan {
  final String id;
  final String buildingId;
  final String buildingName;
  final String floorId;
  final String floorLabel;
  final HazardType hazardType;
  final String title;
  final String summary;
  final String primaryExitLabel;
  final String alternativeExitLabel;
  final String assemblyPointLabel;
  final List<String> instructions;
  final PlanApprovalStatus approvalStatus;
  final String? approvedBy;
  final String? approvedRole;
  final DateTime? approvedAt;
  final DateTime createdAt;

  const EvacuationPlan({
    required this.id,
    required this.buildingId,
    required this.buildingName,
    required this.floorId,
    required this.floorLabel,
    required this.hazardType,
    required this.title,
    required this.summary,
    this.primaryExitLabel = '',
    this.alternativeExitLabel = '',
    this.assemblyPointLabel = '',
    this.instructions = const [],
    this.approvalStatus = PlanApprovalStatus.draft,
    this.approvedBy,
    this.approvedRole,
    this.approvedAt,
    required this.createdAt,
  });

  bool get isApproved => approvalStatus == PlanApprovalStatus.approved;

  EvacuationPlan copyWith({
    String? id,
    String? buildingId,
    String? buildingName,
    String? floorId,
    String? floorLabel,
    HazardType? hazardType,
    String? title,
    String? summary,
    String? primaryExitLabel,
    String? alternativeExitLabel,
    String? assemblyPointLabel,
    List<String>? instructions,
    PlanApprovalStatus? approvalStatus,
    String? approvedBy,
    String? approvedRole,
    DateTime? approvedAt,
    DateTime? createdAt,
  }) {
    return EvacuationPlan(
      id: id ?? this.id,
      buildingId: buildingId ?? this.buildingId,
      buildingName: buildingName ?? this.buildingName,
      floorId: floorId ?? this.floorId,
      floorLabel: floorLabel ?? this.floorLabel,
      hazardType: hazardType ?? this.hazardType,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      primaryExitLabel: primaryExitLabel ?? this.primaryExitLabel,
      alternativeExitLabel: alternativeExitLabel ?? this.alternativeExitLabel,
      assemblyPointLabel: assemblyPointLabel ?? this.assemblyPointLabel,
      instructions: instructions ?? this.instructions,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedRole: approvedRole ?? this.approvedRole,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'buildingId': buildingId,
        'buildingName': buildingName,
        'floorId': floorId,
        'floorLabel': floorLabel,
        'hazardType': hazardType.name,
        'title': title,
        'summary': summary,
        'primaryExitLabel': primaryExitLabel,
        'alternativeExitLabel': alternativeExitLabel,
        'assemblyPointLabel': assemblyPointLabel,
        'instructions': instructions,
        'approvalStatus': approvalStatus.name,
        'approvedBy': approvedBy,
        'approvedRole': approvedRole,
        'approvedAt': approvedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory EvacuationPlan.fromJson(Map<String, dynamic> json) => EvacuationPlan(
        id: json['id'] as String? ?? '',
        buildingId: json['buildingId'] as String? ?? '',
        buildingName: json['buildingName'] as String? ?? '',
        floorId: json['floorId'] as String? ?? '',
        floorLabel: json['floorLabel'] as String? ?? '',
        hazardType: HazardType.values.firstWhere(
          (e) => e.name == json['hazardType'],
          orElse: () => HazardType.fire,
        ),
        title: json['title'] as String? ?? 'Evacuation Plan',
        summary: json['summary'] as String? ?? '',
        primaryExitLabel: json['primaryExitLabel'] as String? ?? '',
        alternativeExitLabel: json['alternativeExitLabel'] as String? ?? '',
        assemblyPointLabel: json['assemblyPointLabel'] as String? ?? '',
        instructions: (json['instructions'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        approvalStatus: PlanApprovalStatus.values.firstWhere(
          (e) => e.name == json['approvalStatus'],
          orElse: () => PlanApprovalStatus.draft,
        ),
        approvedBy: json['approvedBy'] as String?,
        approvedRole: json['approvedRole'] as String?,
        approvedAt: json['approvedAt'] != null
            ? DateTime.tryParse(json['approvedAt'] as String)
            : null,
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
            : DateTime.now(),
      );
}
