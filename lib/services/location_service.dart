import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  final RxString currentLocation = 'Fetching location...'.obs;
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasPermission = false.obs;

  Future<void> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      currentLocation.value = 'Location services disabled';
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        currentLocation.value = 'Location permission denied';
        hasPermission.value = false;
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      currentLocation.value = 'Location permission permanently denied';
      hasPermission.value = false;
      return;
    }

    hasPermission.value = true;
    await getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
      await _reverseGeocode(position.latitude, position.longitude);
    } catch (e) {
      currentLocation.value = 'Unable to get location';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = [
          if (p.subLocality?.isNotEmpty == true) p.subLocality!,
          if (p.locality?.isNotEmpty == true) p.locality!,
          if (p.administrativeArea?.isNotEmpty == true) p.administrativeArea!,
        ];
        currentLocation.value =
            parts.isNotEmpty ? parts.join(', ') : 'Unknown location';
      }
    } catch (e) {
      currentLocation.value =
          '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    }
  }
}
