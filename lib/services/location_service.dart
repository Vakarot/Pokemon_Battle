import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _currentPosition;
  final Distance _distance = Distance();

  Position? get currentPosition => _currentPosition;
  LatLng? get currentLatLng =>
      _currentPosition != null
          ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
          : null;

  // memeriksa izin lokasi
  Future<bool> checkPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Memeriksa apakah layanan lokasi diaktifkan
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Mengambil lokasi saat ini
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkPermissions();
      if (!hasPermission) {
        print('Location permissions denied');
        return null;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return _currentPosition;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  // Menghitung jarak antara dua titik (dalam meter)
  double calculateDistance(LatLng point1, LatLng point2) {
    return _distance.as(LengthUnit.Meter, point1, point2);
  }

  // Menghitung jarak dalam kilometer
  double calculateDistanceKm(LatLng point1, LatLng point2) {
    return _distance.as(LengthUnit.Kilometer, point1, point2);
  }

  // Menghasilkan titik acak dalam radius (dalam meter)
  LatLng generateRandomPointNearby(LatLng center, double radiusInMeters) {
    final random = math.Random();

    // mengonversi radius dari meter ke derajat (perkiraan)
    // 1 degree ≈ 111,320 meters
    final radiusInDegrees = radiusInMeters / 111320;

    // Sudut acak
    final angle = random.nextDouble() * 2 * math.pi;

    // Jarak acak dalam radius
    final distance = math.sqrt(random.nextDouble()) * radiusInDegrees;

    // Hitung koordinat baru
    final lat = center.latitude + (distance * math.cos(angle));
    final lng = center.longitude + (distance * math.sin(angle));

    return LatLng(lat, lng);
  }

  // Menghasilkan beberapa titik acak
  List<LatLng> generateMultiplePoints(
    LatLng center,
    int count,
    double minRadius,
    double maxRadius,
  ) {
    final points = <LatLng>[];
    final random = math.Random();

    for (int i = 0; i < count; i++) {
      // Radius acak antara min dan max
      final radius = minRadius + random.nextDouble() * (maxRadius - minRadius);
      points.add(generateRandomPointNearby(center, radius));
    }

    return points;
  }

  // format jarak untuk tampilan
  String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toInt()}m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)}km';
    }
  }

  // Memeriksa apakah titik berada dalam jangkauan
  bool isWithinRange(LatLng point1, LatLng point2, double maxDistanceMeters) {
    final distance = calculateDistance(point1, point2);
    return distance <= maxDistanceMeters;
  }

  // Mendapatkan aliran pembaruan lokasi
  Stream<Position> getLocationStream() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // pembaruan setiap 10 meter
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
