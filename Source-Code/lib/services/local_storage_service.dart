import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/building.dart';
import '../models/evacuation_plan.dart';
import '../models/user_profile.dart';

class LocalStorageService {
  static const _kUser = 'ef_user_v1';
  static const _kUsers = 'ef_users_v1';
  static const _kBuildings = 'ef_buildings_v1';
  static const _kPlans = 'ef_plans_v1';
  static const _kDarkMode = 'ef_dark_mode_v1';
  static const _kLanguage = 'ef_language_v1';
  static const _kOnboarding = 'ef_onboarding_done_v1';
  static const _kActiveBuilding = 'ef_active_building_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> loadOnboardingDone() async =>
      (await _prefs).getBool(_kOnboarding) ?? false;

  Future<void> saveOnboardingDone(bool value) async =>
      (await _prefs).setBool(_kOnboarding, value);

  Future<bool> loadDarkMode() async =>
      (await _prefs).getBool(_kDarkMode) ?? false;

  Future<void> saveDarkMode(bool value) async =>
      (await _prefs).setBool(_kDarkMode, value);

  Future<String> loadLanguage() async =>
      (await _prefs).getString(_kLanguage) ?? 'en';

  Future<void> saveLanguage(String code) async =>
      (await _prefs).setString(_kLanguage, code);

  Future<String?> loadActiveBuildingId() async =>
      (await _prefs).getString(_kActiveBuilding);

  Future<void> saveActiveBuildingId(String? id) async {
    final p = await _prefs;
    if (id == null) {
      await p.remove(_kActiveBuilding);
    } else {
      await p.setString(_kActiveBuilding, id);
    }
  }

  Future<UserProfile?> loadCurrentUser() async {
    final raw = (await _prefs).getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUser(UserProfile? user) async {
    final p = await _prefs;
    if (user == null) {
      await p.remove(_kUser);
    } else {
      await p.setString(_kUser, jsonEncode(user.toJson()));
    }
  }

  Future<List<UserProfile>> loadAccounts() async {
    final raw = (await _prefs).getString(_kUsers);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => UserProfile.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAccounts(List<UserProfile> users) async {
    final p = await _prefs;
    await p.setString(
      _kUsers,
      jsonEncode(users.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Building>?> loadBuildings() async {
    final raw = (await _prefs).getString(_kBuildings);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Building.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBuildings(List<Building> buildings) async {
    final p = await _prefs;
    await p.setString(
      _kBuildings,
      jsonEncode(buildings.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<EvacuationPlan>> loadPlans() async {
    final raw = (await _prefs).getString(_kPlans);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) =>
              EvacuationPlan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePlans(List<EvacuationPlan> plans) async {
    final p = await _prefs;
    await p.setString(
      _kPlans,
      jsonEncode(plans.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearAll() async => (await _prefs).clear();
}
