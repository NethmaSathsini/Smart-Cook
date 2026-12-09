import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cook/services/user_profile_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late UserProfileService service;

  const uid = 'user_001';
  const fullName = 'Test User';
  const email = 'test@example.com';

  Future<void> createProfile() async {
    await service.createUserProfile(uid: uid, fullName: fullName, email: email);
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    service = UserProfileService(firestore: firestore);
  });

  group('User Profile Service Tests', () {
    test('UPS01 - Creates a new user profile', () async {
      await createProfile();

      final snapshot = await firestore.collection('users').doc(uid).get();

      expect(snapshot.exists, isTrue);
      expect(snapshot.data()?['fullName'], fullName);
      expect(snapshot.data()?['email'], email);
      expect(snapshot.data()?['createdAt'], isA<Timestamp>());
      expect(snapshot.data()?['updatedAt'], isA<Timestamp>());
      expect(snapshot.data()?.containsKey('password'), isFalse);
    });

    test('UPS02 - Trims full name and email', () async {
      await service.createUserProfile(
        uid: uid,
        fullName: '  Test User  ',
        email: '  test@example.com  ',
      );

      final profile = await service.getUserProfile(uid);

      expect(profile?.fullName, fullName);
      expect(profile?.email, email);
    });

    test('UPS03 - Does not overwrite an existing profile', () async {
      await createProfile();

      final original = await firestore.collection('users').doc(uid).get();

      await service.createUserProfile(
        uid: uid,
        fullName: 'Different Name',
        email: 'different@example.com',
      );

      final current = await firestore.collection('users').doc(uid).get();

      expect(current.data(), original.data());
    });

    test('UPS04 - Retrieves an existing profile', () async {
      await createProfile();

      final profile = await service.getUserProfile(uid);

      expect(profile, isNotNull);
      expect(profile?.uid, uid);
      expect(profile?.fullName, fullName);
      expect(profile?.email, email);
    });

    test('UPS05 - Returns null for a missing profile', () async {
      final profile = await service.getUserProfile('missing_user');

      expect(profile, isNull);
    });

    test('UPS06 - Converts Firestore timestamps correctly', () async {
      final createdAt = DateTime.utc(2026, 12, 9);
      final updatedAt = DateTime.utc(2026, 12, 10);

      await firestore.collection('users').doc(uid).set({
        'fullName': fullName,
        'email': email,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      final profile = await service.getUserProfile(uid);

      expect(profile?.createdAt?.toUtc(), createdAt);
      expect(profile?.updatedAt?.toUtc(), updatedAt);
    });

    test('UPS07 - Updates the existing user name', () async {
      await createProfile();

      await service.updateUserProfile(uid: uid, fullName: 'Updated User');

      final profile = await service.getUserProfile(uid);

      expect(profile?.fullName, 'Updated User');
    });

    test('UPS08 - Preserves email and creation timestamp', () async {
      await createProfile();

      final before = await service.getUserProfile(uid);

      await service.updateUserProfile(uid: uid, fullName: 'Updated User');

      final after = await service.getUserProfile(uid);

      expect(after?.email, before?.email);
      expect(after?.createdAt, before?.createdAt);
      expect(after?.updatedAt, isNotNull);
      expect(after!.updatedAt!.isBefore(before!.updatedAt!), isFalse);
    });

    test('UPS09 - Trims the updated full name', () async {
      await createProfile();

      await service.updateUserProfile(uid: uid, fullName: '  Updated User  ');

      final profile = await service.getUserProfile(uid);

      expect(profile?.fullName, 'Updated User');
    });

    test('UPS10 - Rejects updating a missing profile', () async {
      await expectLater(
        service.updateUserProfile(
          uid: 'missing_user',
          fullName: 'Updated User',
        ),
        throwsA(isA<FirebaseException>()),
      );

      final profile = await service.getUserProfile('missing_user');

      expect(profile, isNull);
    });
  });
}