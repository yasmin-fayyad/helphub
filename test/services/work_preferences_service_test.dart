import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/work_preferences_service.dart';

void main() {
  group('WorkPreferencesService', () {
    test('getPreferences returns default preferences when no saved preferences exist',
        () async {
      final mockUser = MockUser(
        uid: 'maintenance-1',
        email: 'maintenance@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('maintenance-1').set({
        'email': 'maintenance@example.com',
        'role': 'maintenance',
      });

      final service = WorkPreferencesService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final preferences = await service.getPreferences();

      expect(preferences['receiveNotifications'], true);
      expect(preferences['availableForTasks'], true);
    });

    test('updatePreference saves receiveNotifications preference', () async {
      final mockUser = MockUser(
        uid: 'maintenance-1',
        email: 'maintenance@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('maintenance-1').set({
        'email': 'maintenance@example.com',
        'role': 'maintenance',
      });

      final service = WorkPreferencesService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await service.updatePreference(
        key: 'receiveNotifications',
        value: false,
      );

      final userDoc =
          await fakeFirestore.collection('users').doc('maintenance-1').get();

      final data = userDoc.data()!;
      final workPreferences = data['workPreferences'];

      expect(workPreferences['receiveNotifications'], false);
    });

    test('updatePreference saves availableForTasks preference', () async {
      final mockUser = MockUser(
        uid: 'maintenance-1',
        email: 'maintenance@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('maintenance-1').set({
        'email': 'maintenance@example.com',
        'role': 'maintenance',
      });

      final service = WorkPreferencesService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await service.updatePreference(
        key: 'availableForTasks',
        value: false,
      );

      final userDoc =
          await fakeFirestore.collection('users').doc('maintenance-1').get();

      final data = userDoc.data()!;
      final workPreferences = data['workPreferences'];

      expect(workPreferences['availableForTasks'], false);
    });

    test('updatePreference throws error when user is not logged in', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final service = WorkPreferencesService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        service.updatePreference(
          key: 'availableForTasks',
          value: false,
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('updatePreference throws error for invalid key', () async {
      final mockUser = MockUser(
        uid: 'maintenance-1',
        email: 'maintenance@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final service = WorkPreferencesService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        service.updatePreference(
          key: 'wrongKey',
          value: true,
        ),
        throwsArgumentError,
      );
    });
  });
}