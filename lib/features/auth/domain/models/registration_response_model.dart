class RegistrationResponseModel {
  String? message;
  Data? data;

  RegistrationResponseModel({this.message, this.data});

  RegistrationResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? username;
  String? role;
  int? teaGardenId;
  int? healthCenterId;
  String? photoUrl;

  Data(
      {this.id,
      this.username,
      this.role,
      this.teaGardenId,
      this.healthCenterId,
      this.photoUrl});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    role = json['role'];
    teaGardenId = json['tea_garden_id'];
    healthCenterId = json['health_center_id'];
    photoUrl = json['photo_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['username'] = this.username;
    data['role'] = this.role;
    data['tea_garden_id'] = this.teaGardenId;
    data['health_center_id'] = this.healthCenterId;
    data['photo_url'] = this.photoUrl;
    return data;
  }
}
