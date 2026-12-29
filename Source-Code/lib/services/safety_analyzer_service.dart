import '../core/utils/id_generator.dart';
import '../models/building.dart';
import '../models/evacuation_plan.dart';
import '../models/safety_issue.dart';
import '../models/safety_marker.dart';

class SafetyAnalyzerService {
  SafetyAnalyzerService._();

  static List<SafetyIssue> analyzeAll({
    required List<Building> buildings,
    required List<EvacuationPlan> plans,
  }) {
    final issues = <SafetyIssue>[];
    for (final b in buildings) {
      issues.addAll(analyzeBuilding(b, plans));
    }
    issues.sort((a, b) => a.severity.index.compareTo(b.severity.index));
    return issues;
  }

  static List<SafetyIssue> analyzeBuilding(
    Building building,
    List<EvacuationPlan> plans,
  ) {
    final issues = <SafetyIssue>[];

    if (building.floors.isEmpty) {
      issues.add(
        SafetyIssue(
          id: IdGenerator.next('issue'),
          buildingId: building.id,
          buildingName: building.name,
          severity: IssueSeverity.critical,
          title: 'No floors configured',
          recommendation:
              'Add at least one floor plan before generating evacuation routes.',
        ),
      );
      return issues;
    }

    for (final floor in building.floors) {
      final exits = floor.exits;
      final availableExits = floor.availableExits;
      final extinguishers = floor.markers
          .where((m) => m.type == SafetyMarkerType.extinguisher)
          .length;
      final firstAid = floor.markers
          .where((m) => m.type == SafetyMarkerType.firstAid)
          .length;
      final alarms = floor.markers
          .where((m) => m.type == SafetyMarkerType.fireAlarm)
          .length;
      final assembly = floor.assemblyPoints.length;

      if (exits.isEmpty) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.critical,
            title: 'Missing emergency exits',
            recommendation:
                'Place at least two verified emergency exits on ${floor.label}.',
          ),
        );
      } else if (availableExits.length < 2) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.warning,
            title: 'Only ${availableExits.length} active exit available',
            recommendation:
                'Add a secondary unblocked exit to ensure an alternative evacuation path.',
          ),
        );
      }

      // Check exits placed inside restricted zones
      for (final exit in exits) {
        if (exit.blocked) {
          issues.add(
            SafetyIssue(
              id: IdGenerator.next('issue'),
              buildingId: building.id,
              buildingName: building.name,
              floorId: floor.id,
              floorLabel: floor.label,
              severity: IssueSeverity.critical,
              title: 'Exit "${exit.label}" is marked blocked',
              recommendation:
                  'Clear obstruction or update route plans to bypass this exit.',
            ),
          );
        }
        final overlapsRestricted = floor.restrictedZones
            .any((z) => z.contains(exit.x, exit.y, pad: 4));
        if (overlapsRestricted) {
          issues.add(
            SafetyIssue(
              id: IdGenerator.next('issue'),
              buildingId: building.id,
              buildingName: building.name,
              floorId: floor.id,
              floorLabel: floor.label,
              severity: IssueSeverity.critical,
              title: 'Exit "${exit.label}" overlaps a restricted zone',
              recommendation:
                  'Move the exit marker or clear the blocked/locked/unsafe zone.',
            ),
          );
        }
      }

      if (extinguishers == 0) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.warning,
            title: 'No fire extinguishers placed',
            recommendation: 'Add fire extinguisher markers near corridors and exits.',
          ),
        );
      }

      if (alarms == 0) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.warning,
            title: 'No fire alarm marker',
            recommendation: 'Mark manual fire alarm pull stations on ${floor.label}.',
          ),
        );
      }

      if (firstAid == 0) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.info,
            title: 'First aid kit not marked',
            recommendation: 'Add a first aid kit location for rapid injury response.',
          ),
        );
      }

      if (assembly == 0) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.warning,
            title: 'No assembly point assigned',
            recommendation: 'Add an outdoor safe assembly point marker on this plan.',
          ),
        );
      }

      if (floor.routes.isEmpty) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.warning,
            title: 'No evacuation routes generated',
            recommendation: 'Open the Map tab and tap "Suggest Safe Route".',
          ),
        );
      }

      // Flag unapproved draft plans
      final floorPlans = plans.where((p) => p.floorId == floor.id).toList();
      if (floorPlans.isEmpty || floorPlans.every((p) => !p.isApproved)) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.info,
            title: 'Plan pending safety officer approval',
            recommendation:
                'Have an authorized safety manager review and approve the evacuation plan.',
          ),
        );
      }

      // Check for accessible exits
      if (exits.isNotEmpty && exits.every((e) => !e.accessible)) {
        issues.add(
          SafetyIssue(
            id: IdGenerator.next('issue'),
            buildingId: building.id,
            buildingName: building.name,
            floorId: floor.id,
            floorLabel: floor.label,
            severity: IssueSeverity.info,
            title: 'No accessible evacuation exit marked',
            recommendation:
                'Identify at least one wheelchair-accessible exit where applicable.',
          ),
        );
      }
    }

    return issues;
  }

  /// Returns a 0..100 readiness score for building comparison cards.
  static int safetyScore(Building building, List<EvacuationPlan> plans) {
    final issues = analyzeBuilding(building, plans);
    int score = 100;
    for (final issue in issues) {
      switch (issue.severity) {
        case IssueSeverity.critical:
          score -= 22;
        case IssueSeverity.warning:
          score -= 10;
        case IssueSeverity.info:
          score -= 4;
      }
    }
    return score.clamp(10, 100);
  }
}
