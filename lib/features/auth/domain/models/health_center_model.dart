// lib/features/auth/domain/models/health_center_model.dart

import 'package:equatable/equatable.dart';

class HealthCenterModel extends Equatable {
  final int id;
  final String? healthCenterCode;
  final String healthCenterName;

  const HealthCenterModel({
    required this.id,
    this.healthCenterCode,
    required this.healthCenterName,
  });

  factory HealthCenterModel.fromJson(Map<String, dynamic> json) {
    return HealthCenterModel(
      id: json['id'] as int,
      healthCenterCode: json['code'] as String?,
      healthCenterName: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'health_center_code': healthCenterCode,
      'health_center_name': healthCenterName,
    };
  }

  @override
  List<Object?> get props => [id, healthCenterCode, healthCenterName];

  @override
  String toString() => healthCenterName;
}
