import 'package:flutter/material.dart';
import 'api_service.dart';

class UserData extends ChangeNotifier {
  UserData._();

  static final UserData instance = UserData._();

  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _vehicleInfo;
  List<Map<String, dynamic>>? _diagnosticInfo;
  Map<String, dynamic>? _maintenanceInfo;
  Map<String, dynamic>? _historyInfo;
  Map<String, dynamic>? _healthInfo;

  Map<String, dynamic>? get userData => _userData;
  Map<String, dynamic>? get vehicleInfo => _vehicleInfo;
  List<Map<String, dynamic>>? get diagnosticInfo => _diagnosticInfo;
  Map<String, dynamic>? get maintenanceInfo => _maintenanceInfo;
  Map<String, dynamic>? get historyInfo => _historyInfo;
  Map<String, dynamic>? get healthInfo => _healthInfo;

  /// Stores the user, vehicle, and diagnostics returned by the backend login endpoint.
  void loadFromLoginResponse(Map<String, dynamic> response) {
    print("Loading user data from login response");
    print(response["diagnosticsInfo"]);
    _maintenanceInfo = null;
    _historyInfo = null;
    _healthInfo = null;
    setUserData(_nestedData(response['userInfo'], 'user'));
    setVehicleInfo(_nestedData(response['vehicleInfo'], 'vehicle'));
    setDiagnosticInfo(_nestedData2(response["diagnosticsInfo"], 'diagnostics'));
  }

  void clear() {
    _userData = null;
    _vehicleInfo = null;
    _diagnosticInfo = null;
    _maintenanceInfo = null;
    _historyInfo = null;
    _healthInfo = null;
    notifyListeners();
  }

  Future<void> loadFromBackend(String userId) async {
    final userResponse = await ApiService.fetchData(
      dest: 'userInfo?user_id=${Uri.encodeQueryComponent(userId)}',
    );
    final vehicleResponse = await ApiService.fetchData(
      dest: 'vehicleInfo?user_id=${Uri.encodeQueryComponent(userId)}',
    );
    final diagnosticsResponse = await ApiService.fetchData(
      dest:
          'diagnosticsInfo?vehicle_id=${Uri.encodeQueryComponent(vehicleResponse?['vehicle']?['id'] ?? '')}',
    );

    _userData = _nestedData(userResponse, 'user');
    _vehicleInfo = _nestedData(vehicleResponse, 'vehicle');
    _diagnosticInfo = _nestedData2(diagnosticsResponse, 'diagnostics');
    notifyListeners();
  }

  List<Map<String, dynamic>>? _nestedData2(dynamic response, String key) {
    if (response is! Map<String, dynamic>) {
      return null;
    }
    final data = response[key];
    return data is List ? List<Map<String, dynamic>>.from(data) : null;
  }

  Map<String, dynamic>? _nestedData(dynamic response, String key) {
    if (response is! Map<String, dynamic>) {
      return null;
    }
    final data = response[key];
    return data is Map<String, dynamic> ? data : null;
  }

  void setUserData(Map<String, dynamic>? data) {
    _userData = data;
    notifyListeners();
  }

  void setVehicleInfo(Map<String, dynamic>? data) {
    _vehicleInfo = data;
    notifyListeners();
  }

  void setDiagnosticInfo(List<Map<String, dynamic>>? data) {
    _diagnosticInfo = data;
    notifyListeners();
  }

  void setMaintenanceInfo(Map<String, dynamic>? data) {
    _maintenanceInfo = data;
    notifyListeners();
  }

  void setHistoryInfo(Map<String, dynamic>? data) {
    _historyInfo = data;
    notifyListeners();
  }

  void setHealthInfo(Map<String, dynamic>? data) {
    _healthInfo = data;
    notifyListeners();
  }
}
