part of 'auth_cubit.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String token;
  final String name;
  final String email;

  AuthSuccess({required this.token, required this.name, required this.email});
}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure({required this.message});
}

// Profile States
class ProfileLoading extends AuthState {}

class ProfileLoaded extends AuthState {
  final UserProfile profile;
  ProfileLoaded({required this.profile});
}

class ProfileFailure extends AuthState {
  final String message;
  ProfileFailure({required this.message});
}

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? fcmToken;
  final DateTime createdAt;
  final NotificationSettings notificationSettings;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.fcmToken,
    required this.createdAt,
    required this.notificationSettings,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      fcmToken: json['fcmToken'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      notificationSettings: NotificationSettings.fromJson(
          json['notificationSettings'] ?? {}),
    );
  }
}

class NotificationSettings {
  final bool orderUpdates;
  final bool paymentUpdates;
  final bool promotions;
  final bool newProducts;

  NotificationSettings({
    required this.orderUpdates,
    required this.paymentUpdates,
    required this.promotions,
    required this.newProducts,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      orderUpdates: json['orderUpdates'] ?? false,
      paymentUpdates: json['paymentUpdates'] ?? false,
      promotions: json['promotions'] ?? false,
      newProducts: json['newProducts'] ?? false,
    );
  }
}