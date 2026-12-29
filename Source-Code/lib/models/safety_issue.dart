enum IssueSeverity { critical, warning, info }

class SafetyIssue {
  final String id;
  final String buildingId;
  final String buildingName;
  final String? floorId;
  final String? floorLabel;
  final IssueSeverity severity;
  final String title;
  final String recommendation;

  const SafetyIssue({
    required this.id,
    required this.buildingId,
    required this.buildingName,
    this.floorId,
    this.floorLabel,
    required this.severity,
    required this.title,
    required this.recommendation,
  });
}
