// lib/modules/work_abroad/providers/geo_providers.dart
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../services/work_abroad_endpoints.dart';

class RegionDto {
  final int id;
  final String name;
  RegionDto({required this.id, required this.name});

  factory RegionDto.fromJson(Map<String, dynamic> j) => RegionDto(
    id: _toInt(j['id'] ?? j['region_id']),
    name: (j['name'] ?? j['region_name'] ?? j['title'] ?? j['region'] ?? '')
        .toString(),
  );
}

class DistrictDto {
  final int id;
  final String name;
  final int? regionId;
  DistrictDto({required this.id, required this.name, this.regionId});

  factory DistrictDto.fromJson(Map<String, dynamic> j) => DistrictDto(
    id: _toInt(j['id'] ?? j['district_id']),
    name: (j['name'] ?? j['district_name'] ?? j['title'] ?? j['district'] ?? '')
        .toString(),
    regionId: _tryInt(j['region_id']),
  );
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}

int? _tryInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is String) return int.tryParse(v);
  return null;
}

/// -------------------------------
/// REGIONS
/// -------------------------------
final regionsProvider = FutureProvider.autoDispose<List<RegionDto>>((ref) async {
  final r = await http.get(
    Uri.parse(WorkAbroadEndpoints.regions),
    headers: const {'Accept': 'application/json'},
  );

  // Surface server errors with body for easier debugging
  if (r.statusCode != 200) {
    throw Exception('Regions ${r.statusCode}: ${r.body}');
  }

  final decoded = jsonDecode(r.body);
  // Handle: [ ... ] OR { data: [ ... ] } OR { status:true, data:{ regions:[...] } }
  List list;
  if (decoded is List) {
    list = decoded;
  } else if (decoded is Map &&
      decoded['data'] is List) {
    list = decoded['data'];
  } else if (decoded is Map &&
      decoded['data'] is Map &&
      (decoded['data']['regions'] is List)) {
    list = decoded['data']['regions'];
  } else {
    list = [];
  }

  return list
      .map((e) => RegionDto.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

/// -------------------------------
/// DISTRICTS (by region)
/// -------------------------------
final districtsByRegionProvider = FutureProvider.family
    .autoDispose<List<DistrictDto>, int>((ref, regionId) async {
  if (regionId <= 0) return [];

  final uri = WorkAbroadEndpoints.districtsByRegionUri(regionId);
  final r = await http.get(uri, headers: const {'Accept': 'application/json'});

  if (r.statusCode != 200) {
    throw Exception('Districts ${r.statusCode}: ${r.body}');
  }

  final decoded = jsonDecode(r.body);

  // Accept common shapes:
  // [ ... ]
  // { data: [ ... ] }
  // { status:true, data:{ districts:[...] } }
  // { districts:[ ... ] }
  List list;
  if (decoded is List) {
    list = decoded;
  } else if (decoded is Map && decoded['data'] is List) {
    list = decoded['data'];
  } else if (decoded is Map && decoded['districts'] is List) {
    list = decoded['districts'];
  } else if (decoded is Map &&
      decoded['data'] is Map &&
      decoded['data']['districts'] is List) {
    list = decoded['data']['districts'];
  } else {
    list = [];
  }

  return list
      .map((e) => DistrictDto.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});
