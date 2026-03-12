import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/gender_detection_service.dart';

class UserProfile {
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final File? profilePhoto;
  final Gender gender;

  UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    this.profilePhoto,
    this.gender = Gender.unknown,
  });

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    File? profilePhoto,
    Gender? gender,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      gender: gender ?? this.gender,
    );
  }
}

class ProfileNotifier extends Notifier<UserProfile> {
  final GenderDetectionService _genderDetectionService = GenderDetectionService();

  @override
  UserProfile build() {
    return UserProfile(
      fullName: 'John Doe',
      email: 'john@example.com',
      phone: '+1 (555) 123-4567',
      address: '123 Main St, City, State 12345',
    );
  }

  void updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? address,
  }) {
    state = state.copyWith(
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
    );
  }

  Future<void> uploadProfilePhoto(File photoFile) async {
    try {
      // Detect gender from photo
      final detectedGender = await _genderDetectionService.detectGender(photoFile);

      state = state.copyWith(
        profilePhoto: photoFile,
        gender: detectedGender,
      );
    } catch (e) {
      print('Error uploading profile photo: $e');
      // Update photo but keep gender unknown if detection fails
      state = state.copyWith(profilePhoto: photoFile);
    }
  }

  void updateGender(Gender gender) {
    state = state.copyWith(gender: gender);
  }
}

// Riverpod Providers
final genderDetectionServiceProvider = Provider<GenderDetectionService>((ref) {
  return GenderDetectionService();
});

final userProfileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  () => ProfileNotifier(),
);
