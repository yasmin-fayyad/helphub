import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/notification_settings_service.dart';

void main() {
  group('NotificationSettingsService', () {
    test('getSettings returns default settings when no saved settings exist',
        () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-1').set({
        'email': 'user@example.com',
        'role': 'resident',
      });

      final service = NotificationSettingsService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final settings = await service.getSettings(role: 'resident');

      expect(settings['reportUpdates'], true);
      expect(settings['announcements'], true);
      expect(settings['messages'], false);
    });

    test('updateSetting saves notification setting in user document', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-1').set({
        'email': 'user@example.com',
        'role': 'maintenance',
      });

      final service = NotificationSettingsService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await service.updateSetting(
        key: 'taskAssignments',
        value: false,
      );

      final userDoc =
          await fakeFirestore.collection('users').doc('user-1').get();

      final data = userDoc.data()!;
      final notificationSettings = data['notificationSettings'];

      expect(notificationSettings['taskAssignments'], false);
    });

    test('getSettings returns saved settings from Firestore', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-1').set({
        'email': 'user@example.com',
        'role': 'resident',
        'notificationSettings': {
          'reportUpdates': false,
          'announcements': false,
          'messages': true,
        },
      });

      final service = NotificationSettingsService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final settings = await service.getSettings(role: 'resident');

      expect(settings['reportUpdates'], false);
      expect(settings['announcements'], false);
      expect(settings['messages'], true);
    });

    test('updateSetting throws error when user is not logged in', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final service = NotificationSettingsService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        service.updateSetting(
          key: 'announcements',
          value: false,
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('updateSetting throws error for invalid setting key', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final service = NotificationSettingsService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        service.updateSetting(
          key: 'wrongKey',
          value: true,
        ),
        throwsArgumentError,
      );
    });
  });
}