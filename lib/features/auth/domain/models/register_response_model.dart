// lib/features/auth/domain/models/register_response_model.dart

import 'package:equatable/equatable.dart';

class RegisterResponseModel extends Equatable {
  final String message;
  final RegisterDataModel data;

  const RegisterResponseModel({
    required this.message,
    required this.data,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      message: json['message'] as String,
      data: RegisterDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }

  @override
  List<Object?> get props => [message, data];
}

class RegisterDataModel extends Equatable {
  final int id;
  final String username;
  final String role;
  final int? teaGardenId;
  final int? healthCenterId;
  final int? crecheId;
  final String? photoUrl;

  const RegisterDataModel({
    required this.id,
    required this.username,
    required this.role,
    this.teaGardenId,
    this.healthCenterId,
    this.crecheId,
    this.photoUrl,
  });

  factory RegisterDataModel.fromJson(Map<String, dynamic> json) {
    return RegisterDataModel(
      id: json['id'] as int,
      username: json['username'] as String,
      role: json['role'] as String,
      teaGardenId: json['tea_garden_id'] as int?,
      healthCenterId: json['health_center_id'] as int?,
      crecheId: json['creche_id'] as int?,
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'tea_garden_id': teaGardenId,
      'health_center_id': healthCenterId,
      'creche_id': crecheId,
      'photo_url': photoUrl,
    };
  }

  @override
  List<Object?> get props =>
      [id, username, role, teaGardenId, healthCenterId, crecheId, photoUrl];
}
