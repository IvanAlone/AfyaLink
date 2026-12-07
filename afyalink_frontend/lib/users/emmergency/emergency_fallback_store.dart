import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyFallbackFacility {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> phoneNumbers;

  const EmergencyFallbackFacility({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumbers,
  });

  factory EmergencyFallbackFacility.fromJson(Map<String, dynamic> json) {
    final numbers = (json['phone_numbers'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .map((number) => number.replaceAll(RegExp(r'[\s().-]'), ''))
        .where((number) => RegExp(r'^\+?[0-9]{7,15}$').hasMatch(number))
        .toSet()
        .toList();

    return EmergencyFallbackFacility(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phoneNumbers: numbers,
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'phone_numbers': phoneNumbers,
  };
}

class EmergencyFallbackStore {
  static const _cacheKey = 'afyalink_emergency_fallback_facilities_v1';
  static const _requestTimeout = Duration(seconds: 5);

  static String apiBaseUrl(TargetPlatform platform) {
    const configuredUrl = String.fromEnvironment('AFYALINK_API_URL');
    if (configuredUrl.isNotEmpty) return configuredUrl;
    return platform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://127.0.0.1:8000';
  }

  static List<EmergencyFallbackFacility> nearestFirst({
    required List<EmergencyFallbackFacility> facilities,
    required double latitude,
    required double longitude,
  }) {
    final ordered = facilities
        .where((facility) => facility.phoneNumbers.isNotEmpty)
        .toList();
    ordered.sort((a, b) {
      final aDistance = _distanceSquared(
        a.latitude,
        a.longitude,
        latitude,
        longitude,
      );
      final bDistance = _distanceSquared(
        b.latitude,
        b.longitude,
        latitude,
        longitude,
      );
      return aDistance.compareTo(bDistance);
    });
    return ordered;
  }

  static double _distanceSquared(
    double facilityLatitude,
    double facilityLongitude,
    double latitude,
    double longitude,
  ) {
    final latitudeDifference = facilityLatitude - latitude;
    final longitudeDifference = facilityLongitude - longitude;
    return latitudeDifference * latitudeDifference +
        longitudeDifference * longitudeDifference;
  }

  /// Refreshes verified facility numbers while online; failures preserve cache.
  Future<List<EmergencyFallbackFacility>> refresh(String apiBaseUrl) async {
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/v1/consumer/emergency/fallback-facilities'))
          .timeout(_requestTimeout);
      if (response.statusCode != 200) return loadCached();

      final payload = jsonDecode(response.body) as List<dynamic>;
      final facilities = payload
          .whereType<Map<String, dynamic>>()
          .map(EmergencyFallbackFacility.fromJson)
          .where((facility) => facility.phoneNumbers.isNotEmpty)
          .toList();

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _cacheKey,
        jsonEncode(facilities.map((facility) => facility.toJson()).toList()),
      );
      return facilities;
    } catch (_) {
      return loadCached();
    }
  }

  Future<List<EmergencyFallbackFacility>> loadCached() async {
    final preferences = await SharedPreferences.getInstance();
    final cached = preferences.getString(_cacheKey);
    if (cached == null) return const [];

    try {
      final payload = jsonDecode(cached) as List<dynamic>;
      return payload
          .whereType<Map<String, dynamic>>()
          .map(EmergencyFallbackFacility.fromJson)
          .where((facility) => facility.phoneNumbers.isNotEmpty)
          .toList();
    } catch (_) {
      await preferences.remove(_cacheKey);
      return const [];
    }
  }
}
