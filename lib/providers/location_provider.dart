import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/checkout/widgets/delivery_pin_picker_modal.dart';
import '../services/location_service.dart';

class LocationProvider extends ChangeNotifier {
  static const String _kLocationLabelKey = 'gebeya_delivery_location_label_v1';
  static const String _kSubcityKey = 'gebeya_delivery_subcity_v1';

  final LocationService _locationService;

  String? _locationLabel;
  String _subcity = 'Bole';
  bool _isDetecting = false;
  bool _permissionDenied = false;
  bool _permissionDeniedForever = false;
  bool _serviceDisabled = false;

  LocationProvider({
    LocationService? locationService,
    bool autoDetectOnInit = true,
  }) : _locationService = locationService ?? LocationService() {
    _initLocation(autoDetect: autoDetectOnInit);
  }

  String? get locationLabel => _locationLabel;
  String get displayLocation =>
      (_locationLabel != null && _locationLabel!.trim().isNotEmpty)
          ? _locationLabel!.trim()
          : 'Select location';
  bool get hasSelectedLocation =>
      _locationLabel != null && _locationLabel!.trim().isNotEmpty;
  String get subcity => _subcity;
  bool get isDetecting => _isDetecting;
  bool get permissionDenied => _permissionDenied;
  bool get permissionDeniedForever => _permissionDeniedForever;
  bool get serviceDisabled => _serviceDisabled;

  Future<void> _initLocation({required bool autoDetect}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLabel = prefs.getString(_kLocationLabelKey);
      final savedSubcity = prefs.getString(_kSubcityKey);

      if (savedSubcity != null && savedSubcity.trim().isNotEmpty) {
        _subcity = savedSubcity.trim();
      }

      if (savedLabel != null && savedLabel.trim().isNotEmpty) {
        _locationLabel = savedLabel.trim();
        notifyListeners();
        return;
      }
    } catch (e) {
      debugPrint('Error loading saved location: $e');
    }

    if (autoDetect) {
      await detectCurrentLocation(requestPermissionIfNeeded: true);
    }
  }

  Future<LocationLookupResult> detectCurrentLocation({
    bool requestPermissionIfNeeded = true,
  }) async {
    _isDetecting = true;
    notifyListeners();

    final result = await _locationService.getCurrentLocationLabel(
      requestPermissionIfNeeded: requestPermissionIfNeeded,
    );

    _isDetecting = false;

    switch (result.status) {
      case LocationLookupStatus.resolved:
        _permissionDenied = false;
        _permissionDeniedForever = false;
        _serviceDisabled = false;
        _locationLabel = result.label;
        if (result.subcity != null && result.subcity!.isNotEmpty) {
          _subcity = result.subcity!;
        }
        await _persistLocation();
        break;
      case LocationLookupStatus.permissionDenied:
        _permissionDenied = true;
        _permissionDeniedForever = false;
        _serviceDisabled = false;
        break;
      case LocationLookupStatus.permissionDeniedForever:
        _permissionDenied = true;
        _permissionDeniedForever = true;
        _serviceDisabled = false;
        break;
      case LocationLookupStatus.serviceDisabled:
        _serviceDisabled = true;
        _permissionDenied = false;
        _permissionDeniedForever = false;
        break;
      case LocationLookupStatus.unavailable:
        // Leave existing location (or null -> "Select location") untouched
        break;
    }

    notifyListeners();
    return result;
  }

  Future<void> setManualLocation(String label, {String? subcity}) async {
    final trimmed = label.trim();
    if (trimmed.isEmpty) {
      await clearLocation();
      return;
    }

    _locationLabel = trimmed;
    _subcity = subcity?.trim().isNotEmpty == true
        ? subcity!.trim()
        : (LocationService.inferSubcityFromText(trimmed) ?? _subcity);
    _permissionDenied = false;
    _permissionDeniedForever = false;
    _serviceDisabled = false;

    await _persistLocation();
    notifyListeners();
  }

  Future<void> setFromLandmarkPoint(DeliveryLocationPoint point) async {
    await setManualLocation(
      '${point.landmark}, ${point.subcity}',
      subcity: point.subcity,
    );
  }

  Future<void> clearLocation() async {
    _locationLabel = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kLocationLabelKey);
    } catch (e) {
      debugPrint('Error clearing saved location: $e');
    }
    notifyListeners();
  }

  Future<bool> openAppSettings() => _locationService.openAppSettings();

  Future<bool> openLocationSettings() => _locationService.openLocationSettings();

  Future<void> _persistLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_locationLabel != null && _locationLabel!.isNotEmpty) {
        await prefs.setString(_kLocationLabelKey, _locationLabel!);
      }
      await prefs.setString(_kSubcityKey, _subcity);
    } catch (e) {
      debugPrint('Error persisting location: $e');
    }
  }
}
