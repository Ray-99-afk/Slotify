import 'package:flutter/material.dart';

class SettingsService extends ChangeNotifier {
  bool _maintenanceMode = false;
  bool _pauseRegistrations = false;
  bool _requireShopApproval = true;
  double _platformCommission = 15.0;

  bool get maintenanceMode => _maintenanceMode;
  bool get pauseRegistrations => _pauseRegistrations;
  bool get requireShopApproval => _requireShopApproval;
  double get platformCommission => _platformCommission;

  void toggleMaintenanceMode(bool value) {
    _maintenanceMode = value;
    notifyListeners();
  }

  void togglePauseRegistrations(bool value) {
    _pauseRegistrations = value;
    notifyListeners();
  }

  void toggleRequireShopApproval(bool value) {
    _requireShopApproval = value;
    notifyListeners();
  }

  void setPlatformCommission(double value) {
    _platformCommission = value;
    notifyListeners();
  }

  void purgeTestData() {
    // In the future this will call the database to clear test users/shops/bookings.
    // For now, we just notify listeners if any UI depends on this event (none currently).
    notifyListeners();
  }
}
