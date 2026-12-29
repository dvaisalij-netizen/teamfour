import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import '../core/l10n/app_strings.dart';
import '../core/utils/id_generator.dart';
import '../models/building.dart';
import '../models/evacuation_plan.dart';
import '../models/evacuation_route.dart';
import '../models/floor_plan.dart';
import '../models/safety_issue.dart';
import '../models/safety_marker.dart';
import '../models/user_profile.dart';
import '../services/firebase_sync_service.dart';
import '../services/local_storage_service.dart';
import '../services/route_planner_service.dart';
import '../services/safety_analyzer_service.dart';
import '../services/template_factory.dart';

class AppController extends ChangeNotifier {
  final LocalStorageService _storage;
  final FirebaseSyncService firebaseSync = const FirebaseSyncService();

  bool _initialized = false;
  bool _onboardingDone = false;
  bool _darkMode = false;
  String _languageCode = 'en';
  int _navIndex = 0;

  UserProfile? _currentUser;
  List<UserProfile> _accounts = [];
  List<Building> _buildings = [];
  List<EvacuationPlan> _plans = [];

  String? _activeBuildingId;
  String? _activeFloorId;
  HazardType _selectedHazard = HazardType.fire;
  bool _accessibleOnly = false;

  AppController({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  bool get initialized => _initialized;
  bool get onboardingDone => _onboardingDone;
  bool get darkMode => _darkMode;
  String get languageCode => _languageCode;
  AppStrings get strings => AppStrings(_languageCode);
  int get navIndex => _navIndex;

  UserProfile? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  List<Building> get buildings => List.unmodifiable(_buildings);
  List<EvacuationPlan> get plans => List.unmodifiable(_plans);

  HazardType get selectedHazard => _selectedHazard;
  bool get accessibleOnly => _accessibleOnly;

  Building? get activeBuilding {
    if (_buildings.isEmpty) return null;
    if (_activeBuildingId != null) {
      final found = _buildings.where((b) => b.id == _activeBuildingId);
      if (found.isNotEmpty) return found.first;
    }
    return _buildings.first;
  }

  FloorPlan? get activeFloor {
    final b = activeBuilding;
    if (b == null || b.floors.isEmpty) return null;
    if (_activeFloorId != null) {
      final found = b.floors.where((f) => f.id == _activeFloorId);
      if (found.isNotEmpty) return found.first;
    }
    return b.floors.first;
  }

  List<SafetyIssue> get allIssues =>
      SafetyAnalyzerService.analyzeAll(buildings: _buildings, plans: _plans);

  int get totalFloors =>
      _buildings.fold(0, (sum, b) => sum + b.floors.length);

  int get totalExits =>
      _buildings.fold(0, (sum, b) => sum + b.totalExits);

  Future<void> init() async {
    _onboardingDone = await _storage.loadOnboardingDone();
    _darkMode = await _storage.loadDarkMode();
    _languageCode = await _storage.loadLanguage();
    _currentUser = await _storage.loadCurrentUser();
    _accounts = await _storage.loadAccounts();
    final savedBuildings = await _storage.loadBuildings();
    _buildings = savedBuildings ?? TemplateFactory.buildStarterTemplates();
    _plans = await _storage.loadPlans();
    _activeBuildingId = await _storage.loadActiveBuildingId();

    if (_plans.isEmpty && _buildings.isNotEmpty && _buildings.first.floors.isNotEmpty) {
      final b = _buildings.first;
      final f = b.floors.first;
      _plans = [
        _createPlanDraft(
          building: b,
          floor: f,
          hazardType: HazardType.fire,
        ),
      ];
      await _storage.savePlans(_plans);
    }

    if (savedBuildings == null) {
      await _storage.saveBuildings(_buildings);
    }

    _activeBuildingId = activeBuilding?.id;
    _activeFloorId = activeFloor?.id;
    _initialized = true;
    notifyListeners();
  }

  static String hashPassword(String raw) {
    final bytes = utf8.encode('evacuation_flow::$raw');
    return sha256.convert(bytes).toString();
  }

  void setNavIndex(int index) {
    _navIndex = index;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    await _storage.saveOnboardingDone(true);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _darkMode = value;
    await _storage.saveDarkMode(value);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    await _storage.saveLanguage(code);
    notifyListeners();
  }

  void setHazard(HazardType hazard) {
    _selectedHazard = hazard;
    notifyListeners();
  }

  void setAccessibleOnly(bool value) {
    _accessibleOnly = value;
    notifyListeners();
  }

  Future<void> selectBuilding(String buildingId, {String? floorId}) async {
    _activeBuildingId = buildingId;
    final b = activeBuilding;
    _activeFloorId = floorId ?? (b != null && b.floors.isNotEmpty ? b.floors.first.id : null);
    await _storage.saveActiveBuildingId(_activeBuildingId);
    notifyListeners();
  }

  void selectFloor(String floorId) {
    _activeFloorId = floorId;
    notifyListeners();
  }

  // --- Auth & Profile ---

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String role = 'Building Safety Manager',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_accounts.any((u) => u.email.toLowerCase() == cleanEmail)) {
      return 'An account with this email already exists.';
    }
    final user = UserProfile(
      id: IdGenerator.next('usr'),
      name: name.trim(),
      email: cleanEmail,
      passwordHash: hashPassword(password),
      role: role.trim().isEmpty ? 'Building Safety Manager' : role.trim(),
      isSafetyOfficer: true,
    );
    _accounts = [..._accounts, user];
    _currentUser = user;
    await _storage.saveAccounts(_accounts);
    await _storage.saveCurrentUser(user);
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final hash = hashPassword(password);
    final match = _accounts.where(
      (u) => u.email.toLowerCase() == cleanEmail && u.passwordHash == hash,
    );
    if (match.isEmpty) {
      return 'Invalid email or password.';
    }
    _currentUser = match.first;
    await _storage.saveCurrentUser(_currentUser);
    notifyListeners();
    return null;
  }

  Future<void> loginAsDemo() async {
    final demo = UserProfile(
      id: 'usr_demo_safety',
      name: 'Arun Kumar',
      email: 'safety.manager@evacuationflow.local',
      passwordHash: hashPassword('demo1234'),
      role: 'Certified Safety Manager',
      isSafetyOfficer: true,
    );
    if (!_accounts.any((u) => u.id == demo.id)) {
      _accounts = [..._accounts, demo];
      await _storage.saveAccounts(_accounts);
    }
    _currentUser = demo;
    await _storage.saveCurrentUser(demo);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String role,
    String? avatarPath,
    bool? isSafetyOfficer,
  }) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      name: name.trim(),
      email: email.trim(),
      role: role.trim(),
      avatarPath: avatarPath,
      isSafetyOfficer: isSafetyOfficer,
    );
    _currentUser = updated;
    _accounts = _accounts.map((u) => u.id == updated.id ? updated : u).toList();
    await _storage.saveCurrentUser(updated);
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.saveCurrentUser(null);
    _navIndex = 0;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    if (_currentUser == null) return;
    final id = _currentUser!.id;
    _accounts = _accounts.where((u) => u.id != id).toList();
    _currentUser = null;
    await _storage.saveAccounts(_accounts);
    await _storage.saveCurrentUser(null);
    _navIndex = 0;
    notifyListeners();
  }

  // --- Buildings & Floors CRUD ---

  Future<Building> addBuilding({
    required String name,
    required String address,
    required String type,
    required int initialFloors,
  }) async {
    final now = DateTime.now();
    final bid = IdGenerator.next('bld');
    final floors = List.generate(
      initialFloors.clamp(1, 30),
      (i) => _blankFloor(bid, i + 1, i == 0 ? 'Ground Floor' : 'Floor ${i + 1}'),
    );
    final building = Building(
      id: bid,
      name: name.trim(),
      address: address.trim(),
      type: type,
      isTemplate: false,
      createdAt: now,
      updatedAt: now,
      floors: floors,
    );
    _buildings = [building, ..._buildings];
    _activeBuildingId = building.id;
    _activeFloorId = floors.first.id;
    await _persistBuildings();
    await _storage.saveActiveBuildingId(_activeBuildingId);
    notifyListeners();
    return building;
  }

  Future<void> updateBuilding({
    required String id,
    required String name,
    required String address,
    required String type,
  }) async {
    _buildings = _buildings.map((b) {
      if (b.id != id) return b;
      return b.copyWith(
        name: name.trim(),
        address: address.trim(),
        type: type,
        updatedAt: DateTime.now(),
      );
    }).toList();
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> deleteBuilding(String id) async {
    _buildings = _buildings.where((b) => b.id != id).toList();
    _plans = _plans.where((p) => p.buildingId != id).toList();
    if (_activeBuildingId == id) {
      _activeBuildingId = _buildings.isNotEmpty ? _buildings.first.id : null;
      _activeFloorId = activeFloor?.id;
    }
    await _persistBuildings();
    await _storage.savePlans(_plans);
    await _storage.saveActiveBuildingId(_activeBuildingId);
    notifyListeners();
  }

  Future<void> addFloor(String buildingId, String label) async {
    _buildings = _buildings.map((b) {
      if (b.id != buildingId) return b;
      final level = b.floors.isEmpty
          ? 1
          : (b.floors.map((f) => f.level).reduce((a, c) => a > c ? a : c) + 1);
      final floor = _blankFloor(buildingId, level, label.trim().isEmpty ? 'Floor $level' : label.trim());
      return b.copyWith(
        floors: [...b.floors, floor],
        updatedAt: DateTime.now(),
      );
    }).toList();
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> deleteFloor(String buildingId, String floorId) async {
    _buildings = _buildings.map((b) {
      if (b.id != buildingId) return b;
      return b.copyWith(
        floors: b.floors.where((f) => f.id != floorId).toList(),
        updatedAt: DateTime.now(),
      );
    }).toList();
    _plans = _plans.where((p) => p.floorId != floorId).toList();
    if (_activeFloorId == floorId) {
      _activeFloorId = activeFloor?.id;
    }
    await _persistBuildings();
    await _storage.savePlans(_plans);
    notifyListeners();
  }

  Future<void> restoreTemplates() async {
    final templates = TemplateFactory.buildStarterTemplates();
    _buildings = [...templates, ..._buildings];
    _activeBuildingId = templates.first.id;
    _activeFloorId = templates.first.floors.first.id;
    await _persistBuildings();
    notifyListeners();
  }

  // --- Floor Map: Zones, Markers, Image, Routes ---

  Future<void> setFloorImage(String buildingId, String floorId, String? imagePath) async {
    _updateFloor(buildingId, floorId, (f) => f.copyWith(imagePath: imagePath, clearImage: imagePath == null));
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> addOrUpdateMarker(String buildingId, String floorId, SafetyMarker marker) async {
    _updateFloor(buildingId, floorId, (f) {
      final exists = f.markers.any((m) => m.id == marker.id);
      final next = exists
          ? f.markers.map((m) => m.id == marker.id ? marker : m).toList()
          : [...f.markers, marker];
      return f.copyWith(markers: next);
    });
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> deleteMarker(String buildingId, String floorId, String markerId) async {
    _updateFloor(buildingId, floorId, (f) {
      return f.copyWith(
        markers: f.markers.where((m) => m.id != markerId).toList(),
        routes: f.routes.where((r) => r.targetExitId != markerId).toList(),
      );
    });
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> addOrUpdateZone(String buildingId, String floorId, FloorZone zone) async {
    _updateFloor(buildingId, floorId, (f) {
      final exists = f.zones.any((z) => z.id == zone.id);
      final next = exists
          ? f.zones.map((z) => z.id == zone.id ? zone : z).toList()
          : [...f.zones, zone];
      return f.copyWith(zones: next);
    });
    await _persistBuildings();
    notifyListeners();
  }

  Future<void> deleteZone(String buildingId, String floorId, String zoneId) async {
    _updateFloor(buildingId, floorId, (f) {
      return f.copyWith(
        zones: f.zones.where((z) => z.id != zoneId).toList(),
      );
    });
    await _persistBuildings();
    notifyListeners();
  }

  /// Generates safe primary & alternative routes from [startRoom] (or first room)
  /// avoiding all blocked, locked, and unsafe zones, and saves a draft plan.
  Future<List<EvacuationRoute>> generateRoutesForActiveFloor({
    FloorZone? startRoom,
    bool savePlanRecord = true,
  }) async {
    final b = activeBuilding;
    final f = activeFloor;
    if (b == null || f == null) return [];

    final room = startRoom ?? (f.rooms.isNotEmpty ? f.rooms.first : null);
    final routes = RoutePlannerService.planRoutes(
      floor: f,
      startRoom: room,
      hazardType: _selectedHazard,
      accessibleOnly: _accessibleOnly,
    );

    _updateFloor(b.id, f.id, (floor) => floor.copyWith(routes: routes));
    await _persistBuildings();

    if (savePlanRecord && routes.isNotEmpty) {
      final updatedFloor = activeFloor!;
      final plan = _createPlanDraft(
        building: activeBuilding!,
        floor: updatedFloor,
        hazardType: _selectedHazard,
      );
      _plans = [plan, ..._plans];
      await _storage.savePlans(_plans);
    }

    notifyListeners();
    return routes;
  }

  Future<void> approvePlan(String planId) async {
    final reviewer = _currentUser;
    _plans = _plans.map((p) {
      if (p.id != planId) return p;
      return p.copyWith(
        approvalStatus: PlanApprovalStatus.approved,
        approvedBy: reviewer?.name ?? 'Safety Officer',
        approvedRole: reviewer?.role ?? 'Authorized Safety Officer',
        approvedAt: DateTime.now(),
      );
    }).toList();
    await _storage.savePlans(_plans);
    notifyListeners();
  }

  Future<void> deletePlan(String planId) async {
    _plans = _plans.where((p) => p.id != planId).toList();
    await _storage.savePlans(_plans);
    notifyListeners();
  }

  // --- Helpers ---

  EvacuationPlan _createPlanDraft({
    required Building building,
    required FloorPlan floor,
    required HazardType hazardType,
  }) {
    final primary = floor.routes.where((r) => r.isPrimary).toList();
    final alt = floor.routes.where((r) => !r.isPrimary).toList();
    final primaryExit = primary.isNotEmpty
        ? floor.markers.where((m) => m.id == primary.first.targetExitId).map((m) => m.label).firstOrNull ?? 'Primary Exit'
        : (floor.availableExits.firstOrNull?.label ?? 'None assigned');
    final altExit = alt.isNotEmpty
        ? floor.markers.where((m) => m.id == alt.first.targetExitId).map((m) => m.label).firstOrNull ?? 'Alternative Exit'
        : (floor.availableExits.length > 1 ? floor.availableExits[1].label : 'None assigned');
    final asm = floor.assemblyPoints.firstOrNull?.label ?? 'Unassigned';

    final avoided = floor.restrictedZones.map((z) => z.label).toList();
    final avoidedText = avoided.isEmpty
        ? 'No restricted zones marked.'
        : 'Avoids restricted zones: ${avoided.join(", ")}.';

    return EvacuationPlan(
      id: IdGenerator.next('plan'),
      buildingId: building.id,
      buildingName: building.name,
      floorId: floor.id,
      floorLabel: floor.label,
      hazardType: hazardType,
      title: '${floor.label} — ${hazardType.label} Plan',
      summary:
          'Primary path directs occupants to $primaryExit with backup via $altExit. $avoidedText Gather at $asm.',
      primaryExitLabel: primaryExit,
      alternativeExitLabel: altExit,
      assemblyPointLabel: asm,
      instructions: hazardType.defaultInstructions,
      approvalStatus: PlanApprovalStatus.draft,
      createdAt: DateTime.now(),
    );
  }

  FloorPlan _blankFloor(String buildingId, int level, String label) {
    final fid = IdGenerator.next('flr');
    return FloorPlan(
      id: fid,
      buildingId: buildingId,
      level: level,
      label: label,
      zones: [
        FloorZone(
          id: IdGenerator.next('zn'),
          label: 'Room 1',
          type: ZoneType.room,
          x: 80,
          y: 80,
          width: 260,
          height: 180,
        ),
        FloorZone(
          id: IdGenerator.next('zn'),
          label: 'Room 2',
          type: ZoneType.room,
          x: 80,
          y: 420,
          width: 260,
          height: 180,
        ),
        FloorZone(
          id: IdGenerator.next('zn'),
          label: 'Main Corridor',
          type: ZoneType.corridor,
          x: 60,
          y: 290,
          width: 820,
          height: 95,
        ),
      ],
      markers: [
        SafetyMarker(
          id: IdGenerator.next('mk'),
          type: SafetyMarkerType.exit,
          label: 'Main Exit',
          x: 910,
          y: 335,
          accessible: true,
        ),
      ],
    );
  }

  void _updateFloor(
    String buildingId,
    String floorId,
    FloorPlan Function(FloorPlan floor) transform,
  ) {
    _buildings = _buildings.map((b) {
      if (b.id != buildingId) return b;
      return b.copyWith(
        updatedAt: DateTime.now(),
        floors: b.floors.map((f) => f.id == floorId ? transform(f) : f).toList(),
      );
    }).toList();
  }

  Future<void> _persistBuildings() => _storage.saveBuildings(_buildings);
}
