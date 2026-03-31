import 'package:geolocator/geolocator.dart';

class LocationPoint {
  const LocationPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class LocationService {
  Future<String?> ensureReady() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'Activa el GPS del dispositivo para tracking en vivo.';
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return 'Permiso de ubicacion denegado.';
    }

    if (permission == LocationPermission.deniedForever) {
      return 'Permiso de ubicacion denegado permanentemente.';
    }

    return null;
  }

  Future<LocationPoint> getCurrentPosition() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
      ),
    );

    return LocationPoint(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
