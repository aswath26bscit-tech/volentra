import 'package:flutter/material.dart';

class OfficeProfile {
  const OfficeProfile({
    this.floor = '',
    this.zone = '',
    this.primaryExit = '',
    this.alternateExit = '',
    this.assemblyPoint = '',
    this.floorWarden = '',
    this.emergencyNumber = '',
    this.themeMode = ThemeMode.system,
  });

  final String floor;
  final String zone;
  final String primaryExit;
  final String alternateExit;
  final String assemblyPoint;
  final String floorWarden;
  final String emergencyNumber;
  final ThemeMode themeMode;

  bool get hasExitDetails =>
      primaryExit.trim().isNotEmpty || assemblyPoint.trim().isNotEmpty;

  OfficeProfile copyWith({
    String? floor,
    String? zone,
    String? primaryExit,
    String? alternateExit,
    String? assemblyPoint,
    String? floorWarden,
    String? emergencyNumber,
    ThemeMode? themeMode,
  }) {
    return OfficeProfile(
      floor: floor ?? this.floor,
      zone: zone ?? this.zone,
      primaryExit: primaryExit ?? this.primaryExit,
      alternateExit: alternateExit ?? this.alternateExit,
      assemblyPoint: assemblyPoint ?? this.assemblyPoint,
      floorWarden: floorWarden ?? this.floorWarden,
      emergencyNumber: emergencyNumber ?? this.emergencyNumber,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'floor': floor,
      'zone': zone,
      'primaryExit': primaryExit,
      'alternateExit': alternateExit,
      'assemblyPoint': assemblyPoint,
      'floorWarden': floorWarden,
      'emergencyNumber': emergencyNumber,
      'themeMode': themeMode.name,
    };
  }

  factory OfficeProfile.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String? ?? ThemeMode.system.name;
    final parsedMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return OfficeProfile(
      floor: json['floor'] as String? ?? '',
      zone: json['zone'] as String? ?? '',
      primaryExit: json['primaryExit'] as String? ?? '',
      alternateExit: json['alternateExit'] as String? ?? '',
      assemblyPoint: json['assemblyPoint'] as String? ?? '',
      floorWarden: json['floorWarden'] as String? ?? '',
      emergencyNumber: json['emergencyNumber'] as String? ?? '',
      themeMode: parsedMode,
    );
  }
}
