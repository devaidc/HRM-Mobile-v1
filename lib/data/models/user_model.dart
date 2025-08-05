import '../../domain/entities/user.dart';

class UserModel extends User {
  UserModel({
    required super.id,
    required super.username,
    super.email,
    super.name,
    super.companyId,
    super.company,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      username: json['username'],
      email: json['email'],
      name: json['name'],
      companyId: json['companyId']?.toString(),
      company: json['company'] != null ? CompanyModel.fromJson(json['company']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'name': name,
      'companyId': companyId,
      'company': company != null ? CompanyModel(
        id: company!.id,
        name: company!.name,
      ).toJson() : null,
    };
  }
}

class CompanyModel extends Company {
  CompanyModel({
    required super.id,
    required super.name,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      id: json['id'].toString(),
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
} 