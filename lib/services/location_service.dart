import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationLookupStatus {
  resolved,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  unavailable,
}

class LocationLookupResult {
  final LocationLookupStatus status;
  final String? label;
  final String? subcity;
  final double? latitude;
  final double? longitude;

  const LocationLookupResult({
    required this.status,
    this.label,
    this.subcity,
    this.latitude,
    this.longitude,
  });

  bool get isResolved => status == LocationLookupStatus.resolved && label != null;
}

class LocationService {
  static const List<String> knownAddisSubcities = [
    'Bole',
    'Kazanchis',
    'Kirkos',
    'Lideta',
    'Yeka',
    'Arada',
    'Gulele',
    'Akaki-Kality',
    'Nifas Silk-Lafto',
    'Kolfe Keranio',
  ];

  /// Attempts to get current GPS coordinates using `geolocator` and reverse-geocode
  /// them into a readable delivery address using `geocoding`.
  Future<LocationLookupResult> getCurrentLocationLabel({
    bool requestPermissionIfNeeded = true,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 4));
      if (!serviceEnabled) {
        return const LocationLookupResult(
          status: LocationLookupStatus.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission()
          .timeout(const Duration(seconds: 4));
      if (permission == LocationPermission.denied && requestPermissionIfNeeded) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationLookupResult(
          status: LocationLookupStatus.permissionDenied,
        );
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationLookupResult(
          status: LocationLookupStatus.permissionDeniedForever,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      String? label;
      String? inferredSubcity;

      try {
        final geocoding = Geocoding();
        final placemarks = await geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          label = formatPlacemarkLabel(placemark);
          inferredSubcity = inferSubcity(placemark);
        }
      } catch (e) {
        debugPrint('Reverse geocoding failed: $e');
      }

      label ??=
          'GPS (${position.latitude.toStringAsFixed(3)}, ${position.longitude.toStringAsFixed(3)})';

      return LocationLookupResult(
        status: LocationLookupStatus.resolved,
        label: label,
        subcity: inferredSubcity,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      debugPrint('Location lookup unavailable: $e');
      return const LocationLookupResult(
        status: LocationLookupStatus.unavailable,
      );
    }
  }

  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  static String? formatPlacemarkLabel(Placemark placemark) {
    final candidates = <String?>[
      placemark.subLocality,
      placemark.subAdministrativeArea,
      placemark.locality,
      placemark.administrativeArea,
      placemark.thoroughfare,
    ];

    final parts = <String>[];
    for (final raw in candidates) {
      final trimmed = raw?.trim() ?? '';
      if (trimmed.isEmpty || trimmed.toLowerCase() == 'unnamed road') continue;
      final alreadyIncluded = parts.any(
        (existing) => existing.toLowerCase() == trimmed.toLowerCase(),
      );
      if (!alreadyIncluded) {
        parts.add(trimmed);
      }
      if (parts.length >= 2) break;
    }

    if (parts.isEmpty) {
      final country = placemark.country?.trim() ?? '';
      return country.isEmpty ? null : country;
    }
    return parts.join(', ');
  }

  static String? inferSubcity(Placemark placemark) {
    final combined = [
      placemark.subLocality,
      placemark.thoroughfare,
      placemark.locality,
      placemark.subAdministrativeArea,
      placemark.name,
    ].whereType<String>().join(' ').toLowerCase();

    for (final subcity in knownAddisSubcities) {
      if (combined.contains(subcity.toLowerCase())) {
        return subcity;
      }
    }
    return null;
  }

  static String? inferSubcityFromText(String text) {
    final lower = text.toLowerCase();
    for (final subcity in knownAddisSubcities) {
      if (lower.contains(subcity.toLowerCase())) {
        return subcity;
      }
    }
    return null;
  }
}
