import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/models/user_profile_model.dart';

void main() {
  final createdAt = DateTime(2026, 12, 9);
  final updatedAt = DateTime(2026, 12, 10);

  group('User Profile Model Tests', () {
    test('UPM01 - Creates user profile correctly', () {
      final profile = UserProfileModel(
        uid: 'user_001',
        fullName: 'Test User',
        email: 'test@example.com',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(profile.uid, 'user_001');
      expect(profile.fullName, 'Test User');
      expect(profile.email, 'test@example.com');
      expect(profile.createdAt, createdAt);
      expect(profile.updatedAt, updatedAt);
    });

    test('UPM02 - Supports nullable timestamps', () {
      const profile = UserProfileModel(
        uid: 'user_001',
        fullName: 'Test User',
        email: 'test@example.com',
      );

      expect(profile.createdAt, isNull);
      expect(profile.updatedAt, isNull);
    });

    test('UPM03 - Creates profile from map', () {
      final profile = UserProfileModel.fromMap(
        uid: 'user_001',
        map: {
          'fullName': 'Test User',
          'email': 'test@example.com',
          'createdAt': createdAt,
          'updatedAt': updatedAt,
        },
      );

      expect(profile.uid, 'user_001');
      expect(profile.fullName, 'Test User');
      expect(profile.email, 'test@example.com');
      expect(profile.createdAt, createdAt);
      expect(profile.updatedAt, updatedAt);
    });

    test('UPM04 - Creates profile from map without timestamps', () {
      final profile = UserProfileModel.fromMap(
        uid: 'user_001',
        map: {'fullName': 'Test User', 'email': 'test@example.com'},
      );

      expect(profile.createdAt, isNull);
      expect(profile.updatedAt, isNull);
    });

    test('UPM05 - Converts profile to map correctly', () {
      final profile = UserProfileModel(
        uid: 'user_001',
        fullName: 'Test User',
        email: 'test@example.com',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(profile.toMap(), {
        'fullName': 'Test User',
        'email': 'test@example.com',
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      });
    });

    test('UPM06 - Excludes UID and password from map', () {
      const profile = UserProfileModel(
        uid: 'user_001',
        fullName: 'Test User',
        email: 'test@example.com',
      );

      final map = profile.toMap();

      expect(map.containsKey('uid'), isFalse);
      expect(map.containsKey('password'), isFalse);
      expect(map.length, 4);
    });

    test('UPM07 - Preserves data during map conversion', () {
      final original = UserProfileModel(
        uid: 'user_001',
        fullName: 'Test User',
        email: 'test@example.com',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final restored = UserProfileModel.fromMap(
        uid: original.uid,
        map: original.toMap(),
      );

      expect(restored.uid, original.uid);
      expect(restored.fullName, original.fullName);
      expect(restored.email, original.email);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
    });
  });
}
