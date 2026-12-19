import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  customer,
  staff,
  manager,
  admin;

  bool get isStaffOrAdmin =>
      this == UserRole.staff ||
      this == UserRole.manager ||
      this == UserRole.admin;

  static UserRole fromString(String? value) {
    return switch (value?.toLowerCase()) {
      'admin' => UserRole.admin,
      'manager' => UserRole.manager,
      'staff' => UserRole.staff,
      _ => UserRole.customer,
    };
  }
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phone = '',
    this.whatsapp = '',
    this.role = UserRole.customer,
    this.isActive = true,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String phone;
  final String whatsapp;
  final UserRole role;
  final bool isActive;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isStaffOrAdmin => role.isStaffOrAdmin;
  bool get isAdmin => role == UserRole.admin;

  UserProfile copyWith({
    String? displayName,
    String? phone,
    String? whatsapp,
    UserRole? role,
    bool? isActive,
    String? photoUrl,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore({bool isCreate = false}) {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'whatsapp': whatsapp,
      'role': role.name,
      'isActive': isActive,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> data, String uid) {
    DateTime? parseDate(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return UserProfile(
      uid: uid,
      email: (data['email'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      whatsapp: (data['whatsapp'] as String?) ?? '',
      role: UserRole.fromString(data['role'] as String?),
      isActive: (data['isActive'] as bool?) ?? true,
      photoUrl: data['photoUrl'] as String?,
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
    );
  }
}
