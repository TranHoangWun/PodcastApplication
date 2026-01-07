import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';


part 'local_user.g.dart';

@HiveType(typeId: 0) // typeId phải là số duy nhất
class LocalUser {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String username; // email làm username

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String password;

  LocalUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.password,
  });

  factory LocalUser.fromJson(Map<String, dynamic> json) {
    return LocalUser(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'email': email,
      'password': password,
    };
  }
}

/*class LocalUser {
  final int id;
  final String username; // có thể dùng email làm username
  final String fullName;
  final String email;
  final String password;

  LocalUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.password,
  });

  factory LocalUser.fromJson(Map<String, dynamic> json) {
    return LocalUser(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'email': email,
      'password': password,
    };
  }
} */
