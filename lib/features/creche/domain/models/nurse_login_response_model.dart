// // lib/features/creche/data/models/login_response_model.dart

// import 'package:equatable/equatable.dart';

// class NurseLoginResponseModel extends Equatable {
//   final String access;
//   final String? refresh;
//   final int userId;
//   final String username;
//   final String role;
//   final List<HealthCenterData> healthCenters;

//   const NurseLoginResponseModel({
//     required this.access,
//     this.refresh,
//     required this.userId,
//     required this.username,
//     required this.role,
//     required this.healthCenters,
//   });

//   factory NurseLoginResponseModel.fromJson(Map<String, dynamic> json) {
//     return NurseLoginResponseModel(
//       access: json['access'] as String,
//       refresh: json['refresh'] as String?,
//       userId: json['user_id'] as int,
//       username: json['username'] as String,
//       role: json['role'] as String,
//       healthCenters: (json['health_centers'] as List)
//           .map((e) => HealthCenterData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'access': access,
//       'refresh': refresh,
//       'user_id': userId,
//       'username': username,
//       'role': role,
//       'health_centers': healthCenters.map((e) => e.toJson()).toList(),
//     };
//   }

//   @override
//   List<Object?> get props =>
//       [access, refresh, userId, username, role, healthCenters];
// }

// // HealthCenterData with toJson
// class HealthCenterData extends Equatable {
//   final int id;
//   final String name;
//   final String teaGarden;
//   final List<PatientData> patients;
//   final List<MedicineData> medicines;
//   final List<MedicineStockData> medicineStock;
//   final List<DoctorAttendanceData> doctorAttendance;
//   final List<NurseAttendanceData> nurseAttendance;

//   const HealthCenterData({
//     required this.id,
//     required this.name,
//     required this.teaGarden,
//     required this.patients,
//     required this.medicines,
//     required this.medicineStock,
//     required this.doctorAttendance,
//     required this.nurseAttendance,
//   });

//   factory HealthCenterData.fromJson(Map<String, dynamic> json) {
//     return HealthCenterData(
//       id: json['id'] as int,
//       name: json['name'] as String,
//       teaGarden: json['tea_garden'] as String,
//       patients: (json['patients'] as List)
//           .map((e) => PatientData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       medicines: (json['medicines'] as List)
//           .map((e) => MedicineData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       medicineStock: (json['medicine_stock'] as List)
//           .map((e) => MedicineStockData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       doctorAttendance: (json['doctor_attendance'] as List)
//           .map((e) => DoctorAttendanceData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       nurseAttendance: (json['nurse_attendance'] as List)
//           .map((e) => NurseAttendanceData.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'tea_garden': teaGarden,
//       'patients': patients.map((e) => e.toJson()).toList(),
//       'medicines': medicines.map((e) => e.toJson()).toList(),
//       'medicine_stock': medicineStock.map((e) => e.toJson()).toList(),
//       'doctor_attendance': doctorAttendance.map((e) => e.toJson()).toList(),
//       'nurse_attendance': nurseAttendance.map((e) => e.toJson()).toList(),
//     };
//   }

//   @override
//   List<Object?> get props => [id, name, teaGarden];
// }

// // PatientData with toJson
// class PatientData extends Equatable {
//   final int id;
//   final String patientName;
//   final int age;

//   const PatientData({
//     required this.id,
//     required this.patientName,
//     required this.age,
//   });

//   factory PatientData.fromJson(Map<String, dynamic> json) {
//     return PatientData(
//       id: json['id'] as int,
//       patientName: json['patient_name'] as String,
//       age: json['age'] as int,
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'patient_name': patientName,
//       'age': age,
//     };
//   }

//   @override
//   List<Object?> get props => [id, patientName, age];
// }

// // MedicineData with toJson
// class MedicineData extends Equatable {
//   final int id;
//   final String name;
//   final String code;

//   const MedicineData({
//     required this.id,
//     required this.name,
//     required this.code,
//   });

//   factory MedicineData.fromJson(Map<String, dynamic> json) {
//     return MedicineData(
//       id: json['id'] as int,
//       name: json['name'] as String,
//       code: json['code'] as String,
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'code': code,
//     };
//   }

//   @override
//   List<Object?> get props => [id, name, code];
// }

// // MedicineStockData with toJson
// class MedicineStockData extends Equatable {
//   final int id;
//   final String medicineName;
//   final String medicineCode;
//   final int healthCenterId;
//   final int currentStockQty;
//   final DateTime lastUpdatedAt;

//   const MedicineStockData({
//     required this.id,
//     required this.medicineName,
//     required this.medicineCode,
//     required this.healthCenterId,
//     required this.currentStockQty,
//     required this.lastUpdatedAt,
//   });

//   factory MedicineStockData.fromJson(Map<String, dynamic> json) {
//     return MedicineStockData(
//       id: json['id'] as int,
//       medicineName: json['medicine_name'] as String,
//       medicineCode: json['medicine_code'] as String,
//       healthCenterId: json['health_center_id'] as int,
//       currentStockQty: json['current_stock_qty'] as int,
//       lastUpdatedAt: DateTime.parse(json['last_updated_at'] as String),
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'medicine_name': medicineName,
//       'medicine_code': medicineCode,
//       'health_center_id': healthCenterId,
//       'current_stock_qty': currentStockQty,
//       'last_updated_at': lastUpdatedAt.toIso8601String(),
//     };
//   }

//   @override
//   List<Object?> get props =>
//       [id, medicineName, medicineCode, healthCenterId, currentStockQty];
// }

// // DoctorAttendanceData with toJson
// class DoctorAttendanceData extends Equatable {
//   final int doctorId;
//   final DateTime date;
//   final int patientsVisited;

//   const DoctorAttendanceData({
//     required this.doctorId,
//     required this.date,
//     required this.patientsVisited,
//   });

//   factory DoctorAttendanceData.fromJson(Map<String, dynamic> json) {
//     return DoctorAttendanceData(
//       doctorId: json['doctor_id'] as int,
//       date: DateTime.parse(json['date'] as String),
//       patientsVisited: json['patients_visited'] as int,
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'doctor_id': doctorId,
//       'date': date.toIso8601String(),
//       'patients_visited': patientsVisited,
//     };
//   }

//   @override
//   List<Object?> get props => [doctorId, date, patientsVisited];
// }

// // NurseAttendanceData with toJson
// class NurseAttendanceData extends Equatable {
//   final int nurseId;
//   final DateTime date;

//   const NurseAttendanceData({
//     required this.nurseId,
//     required this.date,
//   });

//   factory NurseAttendanceData.fromJson(Map<String, dynamic> json) {
//     return NurseAttendanceData(
//       nurseId: json['nurse_id'] as int,
//       date: DateTime.parse(json['date'] as String),
//     );
//   }

//   // Add toJson method
//   Map<String, dynamic> toJson() {
//     return {
//       'nurse_id': nurseId,
//       'date': date.toIso8601String(),
//     };
//   }

//   @override
//   List<Object?> get props => [nurseId, date];
// }
