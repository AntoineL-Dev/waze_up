import 'package:hive_flutter/hive_flutter.dart';
import '../models/morning_action.dart';

// Service pour gérer toutes les interactions avec la base de données locale Hive.
class StorageService {
  static const String _boxName = 'WazeUpBox';
  static const String _actionsKey = 'morning_actions';
  static const String _homeAddressKey = 'home_address';
  static const String _workAddressKey = 'work_address';
  static const String _homeAddressesKey = 'home_addresses';
  static const String _workAddressesKey = 'work_addresses';
  static const String _selectedHomeAddressKey = 'selected_home_address';
  static const String _selectedWorkAddressKey = 'selected_work_address';
  static const String _onboardingCompletedKey = 'has_completed_onboarding';
  static const String _marginEnabledKey = 'margin_enabled';
  static const String _marginMinutesKey = 'margin_minutes';
  static const String _multipleAddressesEnabledKey =
      'multiple_addresses_enabled';
  static const String _daysOffKey = 'days_off';

  // Ouvre la boîte Hive. Doit être appelé au démarrage de l'app.
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MorningActionAdapter());
    await Hive.openBox<dynamic>(_boxName);
  }

  Box<dynamic> get _box => Hive.box<dynamic>(_boxName);

  // Sauvegarde la liste des actions
  Future<void> saveActions(List<MorningAction> actions) async {
    await _box.put(_actionsKey, actions);
  }

  // Récupère la liste des actions
  List<MorningAction> getActions() {
    final actions = _box.get(_actionsKey);
    if (actions == null) {
      return [];
    }
    return List<MorningAction>.from(actions);
  }

  // Sauvegarde l'adresse du domicile
  Future<void> saveHomeAddress(String address) async {
    await _box.put(_homeAddressKey, address);
    if (!isMultipleAddressesEnabled()) {
      await _box.put(_homeAddressesKey, [address]);
      await _box.put(_selectedHomeAddressKey, address);
    } else {
      final addresses = getHomeAddresses();
      if (address.isNotEmpty && !addresses.contains(address)) {
        addresses.add(address);
        await saveHomeAddresses(addresses);
      }
      if (address.isNotEmpty) {
        await setSelectedHomeAddress(address);
      }
    }
  }

  // Récupère l'adresse du domicile
  String getHomeAddress() {
    if (isMultipleAddressesEnabled()) {
      final selected = _box.get(_selectedHomeAddressKey);
      if (selected is String && selected.isNotEmpty) {
        return selected;
      }
      final addresses = getHomeAddresses();
      if (addresses.isNotEmpty) {
        return addresses.first;
      }
    }
    return _box.get(_homeAddressKey, defaultValue: '');
  }

  // Sauvegarde l'adresse du travail
  Future<void> saveWorkAddress(String address) async {
    await _box.put(_workAddressKey, address);
    if (!isMultipleAddressesEnabled()) {
      await _box.put(_workAddressesKey, [address]);
      await _box.put(_selectedWorkAddressKey, address);
    } else {
      final addresses = getWorkAddresses();
      if (address.isNotEmpty && !addresses.contains(address)) {
        addresses.add(address);
        await saveWorkAddresses(addresses);
      }
      if (address.isNotEmpty) {
        await setSelectedWorkAddress(address);
      }
    }
  }

  // Récupère l'adresse du travail
  String getWorkAddress() {
    if (isMultipleAddressesEnabled()) {
      final selected = _box.get(_selectedWorkAddressKey);
      if (selected is String && selected.isNotEmpty) {
        return selected;
      }
      final addresses = getWorkAddresses();
      if (addresses.isNotEmpty) {
        return addresses.first;
      }
    }
    return _box.get(_workAddressKey, defaultValue: '');
  }

  List<String> getHomeAddresses() {
    final stored = _box.get(_homeAddressesKey);
    if (stored is List) {
      return stored.whereType<String>().toList();
    }
    final single = _box.get(_homeAddressKey);
    if (single is String && single.isNotEmpty) {
      return [single];
    }
    return [];
  }

  Future<void> saveHomeAddresses(List<String> addresses) async {
    await _box.put(_homeAddressesKey, addresses);
    if (addresses.isNotEmpty) {
      await _box.put(_homeAddressKey, addresses.first);
    } else {
      await _box.put(_homeAddressKey, '');
    }
  }

  List<String> getWorkAddresses() {
    final stored = _box.get(_workAddressesKey);
    if (stored is List) {
      return stored.whereType<String>().toList();
    }
    final single = _box.get(_workAddressKey);
    if (single is String && single.isNotEmpty) {
      return [single];
    }
    return [];
  }

  Future<void> saveWorkAddresses(List<String> addresses) async {
    await _box.put(_workAddressesKey, addresses);
    if (addresses.isNotEmpty) {
      await _box.put(_workAddressKey, addresses.first);
    } else {
      await _box.put(_workAddressKey, '');
    }
  }

  Future<void> setSelectedHomeAddress(String address) async {
    await _box.put(_selectedHomeAddressKey, address);
    await _box.put(_homeAddressKey, address);
  }

  String? getSelectedHomeAddress() {
    final value = _box.get(_selectedHomeAddressKey);
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  Future<void> setSelectedWorkAddress(String address) async {
    await _box.put(_selectedWorkAddressKey, address);
    await _box.put(_workAddressKey, address);
  }

  String? getSelectedWorkAddress() {
    final value = _box.get(_selectedWorkAddressKey);
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  bool isFirstLaunch() {
    final rawValue = _box.get(_onboardingCompletedKey);
    if (rawValue is bool) {
      return !rawValue;
    }
    return true;
  }

  Future<void> setOnboardingCompleted([bool completed = true]) async {
    await _box.put(_onboardingCompletedKey, completed);
  }

  bool isMarginEnabled() {
    final raw = _box.get(_marginEnabledKey);
    if (raw is bool) return raw;
    return false;
  }

  Future<void> setMarginEnabled(bool enabled) async {
    await _box.put(_marginEnabledKey, enabled);
  }

  int getMarginMinutes() {
    final raw = _box.get(_marginMinutesKey);
    if (raw is int) return raw;
    return 0;
  }

  Future<void> setMarginMinutes(int minutes) async {
    await _box.put(_marginMinutesKey, minutes);
  }

  bool isMultipleAddressesEnabled() {
    final raw = _box.get(_multipleAddressesEnabledKey);
    if (raw is bool) return raw;
    return false;
  }

  Future<void> setMultipleAddressesEnabled(bool enabled) async {
    await _box.put(_multipleAddressesEnabledKey, enabled);
    if (!enabled) {
      final home = getHomeAddress();
      await _box.put(
          _homeAddressesKey, home.isNotEmpty ? <String>[home] : <String>[]);
      final work = getWorkAddress();
      await _box.put(
          _workAddressesKey, work.isNotEmpty ? <String>[work] : <String>[]);
      await _box.delete(_selectedHomeAddressKey);
      await _box.delete(_selectedWorkAddressKey);
    } else {
      final home = getHomeAddress();
      if (home.isNotEmpty) {
        final homes = getHomeAddresses();
        if (!homes.contains(home)) {
          homes.insert(0, home);
          await saveHomeAddresses(homes);
        }
        await setSelectedHomeAddress(home);
      }
      final work = getWorkAddress();
      if (work.isNotEmpty) {
        final works = getWorkAddresses();
        if (!works.contains(work)) {
          works.insert(0, work);
          await saveWorkAddresses(works);
        }
        await setSelectedWorkAddress(work);
      }
    }
  }

  List<int> getDaysOff() {
    final stored = _box.get(_daysOffKey);
    if (stored is List) {
      return stored.whereType<int>().toSet().toList()..sort();
    }
    return [];
  }

  Future<void> setDaysOff(List<int> days) async {
    final uniqueSorted = days.toSet().toList()..sort();
    await _box.put(_daysOffKey, uniqueSorted);
  }
}
