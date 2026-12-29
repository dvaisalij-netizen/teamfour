import '../core/utils/id_generator.dart';
import '../models/building.dart';
import '../models/evacuation_route.dart';
import '../models/floor_plan.dart';
import '../models/safety_marker.dart';
import 'route_planner_service.dart';

/// Generates 5 clearly labeled, editable sample building templates:
/// Apartment, School, College, Hospital, and Office.
class TemplateFactory {
  TemplateFactory._();

  static List<Building> buildStarterTemplates() {
    return [
      _officeTemplate(),
      _apartmentTemplate(),
      _schoolTemplate(),
      _collegeTemplate(),
      _hospitalTemplate(),
    ];
  }

  static Building _officeTemplate() {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final f1 = _createFloor(
      buildingId: bid,
      level: 1,
      label: 'Ground Floor',
      roomNames: ['Lobby', 'Conference A', 'Workspace East', 'Server Room'],
      restrictedLabel: 'Utility / Locked',
    );
    final f2 = _createFloor(
      buildingId: bid,
      level: 2,
      label: 'First Floor',
      roomNames: ['Exec Suite', 'Design Lab', 'Open Desk Area', 'Pantry'],
      restrictedLabel: 'Maintenance Block',
    );
    return Building(
      id: bid,
      name: 'Skyline Tech Office (Sample Template)',
      address: '42 Innovation Park, Chennai',
      type: 'Office',
      isTemplate: true,
      createdAt: now,
      updatedAt: now,
      floors: [f1, f2],
    );
  }

  static Building _apartmentTemplate() {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final f1 = _createFloor(
      buildingId: bid,
      level: 1,
      label: 'Ground Floor',
      roomNames: ['Flat 101', 'Flat 102', 'Flat 103', 'Meter Room'],
      restrictedLabel: 'Locked Storage',
    );
    final f2 = _createFloor(
      buildingId: bid,
      level: 2,
      label: 'Floor 2',
      roomNames: ['Flat 201', 'Flat 202', 'Flat 203', 'Community Hall'],
      restrictedLabel: 'Repair Zone',
    );
    return Building(
      id: bid,
      name: 'Greenview Residency (Sample Template)',
      address: '18 Lakefront Road, Coimbatore',
      type: 'Apartment',
      isTemplate: true,
      createdAt: now,
      updatedAt: now,
      floors: [f1, f2],
    );
  }

  static Building _schoolTemplate() {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final f1 = _createFloor(
      buildingId: bid,
      level: 1,
      label: 'Ground Floor',
      roomNames: ['Class 1A', 'Class 1B', 'Staff Room', 'Science Lab'],
      restrictedLabel: 'Chemical Store',
    );
    return Building(
      id: bid,
      name: 'Sunrise Public School (Sample Template)',
      address: '7 Gandhi Avenue, Madurai',
      type: 'School',
      isTemplate: true,
      createdAt: now,
      updatedAt: now,
      floors: [f1],
    );
  }

  static Building _collegeTemplate() {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final f1 = _createFloor(
      buildingId: bid,
      level: 1,
      label: 'Academic Block - G',
      roomNames: ['Lecture Hall 1', 'Lecture Hall 2', 'Computer Lab', 'Library'],
      restrictedLabel: 'Electrical Room',
    );
    final f2 = _createFloor(
      buildingId: bid,
      level: 2,
      label: 'Academic Block - 1F',
      roomNames: ['Seminar Hall', 'Dept Office', 'Electronics Lab', 'Lounge'],
      restrictedLabel: 'Under Renovation',
    );
    return Building(
      id: bid,
      name: 'Metro Engineering College (Sample Template)',
      address: '105 Campus Highway, Trichy',
      type: 'College',
      isTemplate: true,
      createdAt: now,
      updatedAt: now,
      floors: [f1, f2],
    );
  }

  static Building _hospitalTemplate() {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final f1 = _createFloor(
      buildingId: bid,
      level: 1,
      label: 'Emergency & OPD',
      roomNames: ['Triage', 'OPD Wing', 'Pharmacy', 'Diagnostics'],
      restrictedLabel: 'Oxygen Plant',
    );
    final f2 = _createFloor(
      buildingId: bid,
      level: 2,
      label: 'General Ward - 1F',
      roomNames: ['Ward A', 'Ward B', 'Nurse Station', 'Recovery Room'],
      restrictedLabel: 'Isolation Lock',
    );
    return Building(
      id: bid,
      name: 'CareFirst Medical Center (Sample Template)',
      address: '29 Hospital Road, Salem',
      type: 'Hospital',
      isTemplate: true,
      createdAt: now,
      updatedAt: now,
      floors: [f1, f2],
    );
  }

  static FloorPlan _createFloor({
    required String buildingId,
    required int level,
    required String label,
    required List<String> roomNames,
    required String restrictedLabel,
  }) {
    final fid = IdGenerator.next('flr');
    final r0 = FloorZone(
      id: IdGenerator.next('zn'),
      label: roomNames[0],
      type: ZoneType.room,
      x: 70,
      y: 70,
      width: 240,
      height: 180,
    );
    final r1 = FloorZone(
      id: IdGenerator.next('zn'),
      label: roomNames[1],
      type: ZoneType.room,
      x: 360,
      y: 70,
      width: 250,
      height: 180,
    );
    final r2 = FloorZone(
      id: IdGenerator.next('zn'),
      label: roomNames[2],
      type: ZoneType.room,
      x: 70,
      y: 410,
      width: 240,
      height: 190,
    );
    final r3 = FloorZone(
      id: IdGenerator.next('zn'),
      label: roomNames[3],
      type: ZoneType.room,
      x: 360,
      y: 410,
      width: 250,
      height: 190,
    );
    final mainCorridor = FloorZone(
      id: IdGenerator.next('zn'),
      label: 'Main Corridor',
      type: ZoneType.corridor,
      x: 60,
      y: 280,
      width: 820,
      height: 100,
    );
    final accessibleCorridor = FloorZone(
      id: IdGenerator.next('zn'),
      label: 'Accessible Path',
      type: ZoneType.accessiblePath,
      x: 645,
      y: 70,
      width: 90,
      height: 530,
    );
    final restricted = FloorZone(
      id: IdGenerator.next('zn'),
      label: restrictedLabel,
      type: ZoneType.locked,
      x: 760,
      y: 420,
      width: 150,
      height: 150,
    );

    final markers = [
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.exit,
        label: 'East Main Exit',
        x: 920,
        y: 330,
        accessible: true,
        verified: true,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.exit,
        label: 'North Exit',
        x: 690,
        y: 52,
        accessible: true,
        verified: true,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.staircase,
        label: 'Stairwell A',
        x: 110,
        y: 330,
        accessible: false,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.extinguisher,
        label: 'EXT-01',
        x: 340,
        y: 300,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.fireAlarm,
        label: 'ALM-01',
        x: 625,
        y: 300,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.firstAid,
        label: 'First Aid',
        x: 500,
        y: 355,
      ),
      SafetyMarker(
        id: IdGenerator.next('mk'),
        type: SafetyMarkerType.assemblyPoint,
        label: 'Assembly Lawn',
        x: 920,
        y: 120,
      ),
    ];

    final baseFloor = FloorPlan(
      id: fid,
      buildingId: buildingId,
      level: level,
      label: label,
      zones: [r0, r1, r2, r3, mainCorridor, accessibleCorridor, restricted],
      markers: markers,
    );

    final routes = RoutePlannerService.planRoutes(
      floor: baseFloor,
      startRoom: r0,
      hazardType: HazardType.fire,
      accessibleOnly: false,
    );

    return baseFloor.copyWith(routes: routes);
  }
}
