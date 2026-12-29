import 'package:evacuation_flow/app.dart';
import 'package:evacuation_flow/models/evacuation_route.dart';
import 'package:evacuation_flow/models/floor_plan.dart';
import 'package:evacuation_flow/models/safety_issue.dart';
import 'package:evacuation_flow/models/safety_marker.dart';
import 'package:evacuation_flow/services/route_planner_service.dart';
import 'package:evacuation_flow/services/safety_analyzer_service.dart';
import 'package:evacuation_flow/services/template_factory.dart';
import 'package:evacuation_flow/state/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('TemplateFactory creates 5 labeled editable templates', () {
    final templates = TemplateFactory.buildStarterTemplates();
    expect(templates.length, 5);
    expect(templates.every((b) => b.isTemplate), isTrue);
    final types = templates.map((b) => b.type).toSet();
    expect(types, containsAll(['Office', 'Apartment', 'School', 'College', 'Hospital']));
  });

  test('RoutePlannerService avoids blocked/locked/unsafe zones', () {
    final room = FloorZone(
      id: 'r1',
      label: 'Room 1',
      type: ZoneType.room,
      x: 50,
      y: 240,
      width: 140,
      height: 160,
    );
    final barrier = FloorZone(
      id: 'b1',
      label: 'Locked Fire Wall',
      type: ZoneType.locked,
      x: 420,
      y: 120,
      width: 120,
      height: 440,
    );
    final exit1 = SafetyMarker(
      id: 'e1',
      type: SafetyMarkerType.exit,
      label: 'East Exit',
      x: 900,
      y: 320,
      accessible: true,
    );
    final exit2 = SafetyMarker(
      id: 'e2',
      type: SafetyMarkerType.exit,
      label: 'North Exit',
      x: 700,
      y: 60,
      accessible: true,
    );

    final floor = FloorPlan(
      id: 'f1',
      buildingId: 'bld1',
      level: 1,
      label: 'Ground',
      zones: [room, barrier],
      markers: [exit1, exit2],
    );

    final routes = RoutePlannerService.planRoutes(
      floor: floor,
      startRoom: room,
      hazardType: HazardType.fire,
    );

    expect(routes, isNotEmpty);
    for (final r in routes) {
      for (final pt in r.waypoints) {
        expect(barrier.contains(pt.x, pt.y), isFalse,
            reason: 'Route must not pass through locked/blocked zone');
      }
      expect(r.avoidedZones, contains('Locked Fire Wall'));
    }
  });

  test('RoutePlannerService ignores blocked exits', () {
    final floor = FloorPlan(
      id: 'f1',
      buildingId: 'bld1',
      level: 1,
      label: 'Ground',
      zones: const [
        FloorZone(id: 'r1', label: 'Room', type: ZoneType.room, x: 80, y: 200, width: 140, height: 140),
      ],
      markers: const [
        SafetyMarker(
          id: 'e1',
          type: SafetyMarkerType.exit,
          label: 'Blocked Exit',
          x: 800,
          y: 250,
          blocked: true,
        ),
      ],
    );

    final routes = RoutePlannerService.planRoutes(
      floor: floor,
      startRoom: floor.rooms.first,
      hazardType: HazardType.fire,
    );

    expect(routes, isEmpty);
  });

  test('SafetyAnalyzerService detects missing exits as critical', () {
    final template = TemplateFactory.buildStarterTemplates().first;
    final stripped = template.copyWith(
      floors: [template.floors.first.copyWith(markers: const [], routes: const [])],
    );
    final issues = SafetyAnalyzerService.analyzeBuilding(stripped, const []);
    expect(
      issues.any((i) => i.severity == IssueSeverity.critical && i.title.contains('Missing')),
      isTrue,
    );
    expect(SafetyAnalyzerService.safetyScore(stripped, const []), lessThan(80));
  });

  test('AppController supports EN/TA switching and password hashing', () async {
    final c = AppController();
    await c.init();
    expect(c.strings.t('nav_dashboard'), 'Dashboard');
    await c.setLanguage('ta');
    expect(c.strings.t('nav_dashboard'), 'முகப்பு');
    expect(AppController.hashPassword('secret'), isNot('secret'));
  });

  testWidgets('EvacuationFlowApp renders onboarding cleanly', (tester) async {
    final c = AppController();
    await c.init();
    await tester.pumpWidget(EvacuationFlowApp(controller: c, skipSplash: true));
    await tester.pumpAndSettle();
    expect(find.text('Manage Multiple Buildings'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
