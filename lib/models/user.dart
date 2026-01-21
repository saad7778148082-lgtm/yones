// تحديث نموذج المستخدم ليتوافق مع Firebase

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid; // معرف فريد من Firebase
  final String username;
  final String email;
  final DateTime joinDate;
  final String? profileImage;

  UserModel({
    required this.uid,
    required this.username,
    required this.email,
    required this.joinDate,
    this.profileImage,
  });

  // دالة لنسخ المستخدم مع تحديث بعض القيم
  UserModel copyWith({
    String? username,
    String? email,
    DateTime? joinDate,
    String? profileImage,
  }) {
    return UserModel(
      uid: uid,
      username: username ?? this.username,
      email: email ?? this.email,
      joinDate: joinDate ?? this.joinDate,
      profileImage: profileImage ?? this.profileImage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'joinDate': joinDate,
      'profileImage': profileImage,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      joinDate: (map['joinDate'] as Timestamp).toDate(),
      profileImage: map['profileImage'],
    );
  }
}

// يمكنك إزالة Hive adapter إذا لم تعد بحاجة إليه
// أو الاحتفاظ به للتخزين المحلي المؤقت