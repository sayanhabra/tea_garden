// lib/features/auth/domain/models/tea_garden_list_model.dart

class TeaGardenListModel {
  final int id;
  final String? teaGardenCode;
  final String teaGardenName;

  TeaGardenListModel({
    required this.id,
    required this.teaGardenCode,
    required this.teaGardenName,
  });

  factory TeaGardenListModel.fromJson(Map<String, dynamic> json) {
    return TeaGardenListModel(
      id: json['id'] as int,
      teaGardenCode: json['tea_garden_code'] as String?,
      teaGardenName: json['tea_garden_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tea_garden_code': teaGardenCode,
      'tea_garden_name': teaGardenName,
    };
  }

  @override
  String toString() => teaGardenName;
}
