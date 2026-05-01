import 'package:equatable/equatable.dart';

class CrecheListResponseModel extends Equatable {
  final int id;
  final String? crecheCode;
  final String crecheName;

  const CrecheListResponseModel({
    required this.id,
    this.crecheCode,
    required this.crecheName,
  });

  factory CrecheListResponseModel.fromJson(Map<String, dynamic> json) {
    return CrecheListResponseModel(
      id: json['id'] as int,
      crecheCode: json['creche_code'] as String?,
      crecheName: json['creche_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creche_code': crecheCode,
      'creche_name': crecheName,
    };
  }

  @override
  List<Object?> get props => [id, crecheCode, crecheName];

  @override
  String toString() => crecheName;
}
