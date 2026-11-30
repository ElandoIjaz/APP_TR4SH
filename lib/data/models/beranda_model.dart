import 'package:flutter/material.dart';
import 'package:test23/core/api_config.dart';
import 'package:test23/core/validators/konten_validator.dart';
import 'package:test23/data/models/konten_model.dart';
import 'package:test23/data/models/tracking_setor_model.dart';

class BerandaMediaHelper {
  static String? resolveImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return null;
    final trimmed = rawUrl.trim();
    final ytThumb = KontenValidator.getYoutubeThumbnail(trimmed);
    if (ytThumb != null && ytThumb.startsWith('http')) {
      return ytThumb;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$base/$cleanPath';
  }
}

class BerandaSummaryModel {
  final List<KontenModel> edukasiList;
  final List<PengajuanSetorModel> acceptedSampahList;
  final double totalKg;
  final int totalCount;

  const BerandaSummaryModel({
    this.edukasiList = const [],
    this.acceptedSampahList = const [],
    this.totalKg = 0.0,
    this.totalCount = 0,
  });

  KontenModel? get firstEdukasi =>
      edukasiList.isNotEmpty ? edukasiList.first : null;

  String get formattedTotalKg => '${totalKg.toStringAsFixed(1)} kg';

  String get formattedTrendPercent => '+$totalCount setoran';

  List<Map<String, dynamic>> get rawAcceptedMaps =>
      acceptedSampahList.map((e) => e.toMap()).toList();

  BerandaSummaryModel copyWith({
    List<KontenModel>? edukasiList,
    List<PengajuanSetorModel>? acceptedSampahList,
    double? totalKg,
    int? totalCount,
  }) {
    return BerandaSummaryModel(
      edukasiList: edukasiList ?? this.edukasiList,
      acceptedSampahList: acceptedSampahList ?? this.acceptedSampahList,
      totalKg: totalKg ?? this.totalKg,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class KategoriSampahInfoModel {
  final String title;
  final String badge;
  final String subtitle;
  final String description;
  final IconData icon;

  const KategoriSampahInfoModel({
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.description,
    required this.icon,
  });
}