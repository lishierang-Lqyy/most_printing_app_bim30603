import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  // Most Printing Enterprise (Bandar Universiti, Parit Raja, near UTHM)
  static const double shopLatitude = 1.855500;
  static const double shopLongitude = 103.075900;
  static const String shopAddress =
      "31, Jalan Universiti 1, Bandar Universiti, 86400 Parit Raja, Johor Darul Ta'zim";
  static const String shopPhone = '019-400 2456';
  static const String shopOpeningHours =
      'Sun - Thu: 9:00 AM - 10:00 PM\nFri: 9:00 AM - 7:00 PM\nSat: Closed';

  /// Returns true if the shop is currently open based on working hours
  static bool isShopOpen([DateTime? dateTime]) {
    final now = dateTime ?? DateTime.now();
    if (now.weekday == DateTime.saturday) {
      return false;
    }
    if (now.weekday == DateTime.friday) {
      return now.hour >= 9 && now.hour < 19;
    }
    // Sunday to Thursday: 9:00 AM to 10:00 PM
    return now.hour >= 9 && now.hour < 22;
  }

  /// Requests location permission and returns user's distance to shop in km
  Future<double?> getDistanceToShop() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );

      final distanceInMeters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        shopLatitude,
        shopLongitude,
      );

      return distanceInMeters / 1000.0; // in km
    } catch (e) {
      debugPrint('Error getting GPS location: $e');
      return null;
    }
  }

  /// Launch external Google Maps navigation to exact shop address
  Future<bool> openGoogleMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent("Most Printing $shopAddress")}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch maps: $e');
    }
    return false;
  }

  /// Launch WhatsApp chat to Most Printing staff (019-400 2456)
  Future<bool> openWhatsApp({
    String message = 'Hello Most Printing, I have an inquiry about my print order.',
  }) async {
    var cleanPhone = shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '6$cleanPhone';
    }
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}');
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
    }
    return false;
  }
}
