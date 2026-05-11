class CrecheLoginResponseModel {
  final String access;
  final String?
      refresh; // Added as your logic previously referenced a refresh token
  final int? userId;
  final String? username;
  final String? role;
  final List<Creche>? creches;

  CrecheLoginResponseModel({
    required this.access,
    this.refresh,
    this.userId,
    this.username,
    this.role,
    this.creches,
  });

  factory CrecheLoginResponseModel.fromJson(Map<String, dynamic> json) {
    return CrecheLoginResponseModel(
      access: json['access'] ?? '',
      refresh: json['refresh'], // Ensure your backend sends this key
      userId: json['user_id'],
      username: json['username'],
      role: json['role'],
      creches: json['creches'] != null
          ? List<Creche>.from(json['creches'].map((x) => Creche.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'access': access,
        'refresh': refresh,
        'user_id': userId,
        'username': username,
        'role': role,
        'creches': creches?.map((x) => x.toJson()).toList(),
      };
}

class Creche {
  final int? id;
  final String? name;
  final String? teaGarden;
  final List<Child>? children;
  final List<FoodMonitoring>? foodMonitorings;

  Creche({
    this.id,
    this.name,
    this.teaGarden,
    this.children,
    this.foodMonitorings,
  });

  factory Creche.fromJson(Map<String, dynamic> json) {
    return Creche(
      id: json['id'],
      name: json['name'],
      teaGarden: json['tea_garden'],
      children: json['children'] != null
          ? List<Child>.from(json['children'].map((x) => Child.fromJson(x)))
          : null,
      foodMonitorings: json['food_monitorings'] != null
          ? List<FoodMonitoring>.from(
              json['food_monitorings'].map((x) => FoodMonitoring.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tea_garden': teaGarden,
        'children': children?.map((x) => x.toJson()).toList(),
        'food_monitorings': foodMonitorings?.map((x) => x.toJson()).toList(),
      };
}

class Child {
  final int? id;
  final String? name;
  final int? ageYears;
  final String? gender;
  final LatestAttendance? latestAttendance;

  Child(
      {this.id, this.name, this.ageYears, this.gender, this.latestAttendance});

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'],
      name: json['name'],
      ageYears: json['age_years'],
      gender: json['gender'],
      latestAttendance: json['latest_attendance'] != null
          ? LatestAttendance.fromJson(json['latest_attendance'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age_years': ageYears,
        'gender': gender,
        'latest_attendance': latestAttendance?.toJson(),
      };
}

class LatestAttendance {
  final String? attendanceDate;
  final String? status;

  LatestAttendance({this.attendanceDate, this.status});

  factory LatestAttendance.fromJson(Map<String, dynamic> json) {
    return LatestAttendance(
      attendanceDate: json['attendance_date'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
        'attendance_date': attendanceDate,
        'status': status,
      };
}

class FoodMonitoring {
  final String? mealType;
  final String? description;
  final double? calories;
  final String? date;

  FoodMonitoring({this.mealType, this.description, this.calories, this.date});

  factory FoodMonitoring.fromJson(Map<String, dynamic> json) {
    return FoodMonitoring(
      mealType: json['meal_type'],
      description: json['description'],
      calories: json['calories'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() => {
        'meal_type': mealType,
        'description': description,
        'calories': calories,
        'date': date,
      };
}
