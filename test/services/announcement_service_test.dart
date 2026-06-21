import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/announcement_service.dart';

void main() {
  group('AnnouncementService', () {
    test('createAnnouncement creates announcement document in Firestore',
        () async {
      final mockUser = MockUser(
        uid: 'admin-1',
        email: 'admin@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final announcementService = AnnouncementService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final announcementId = await announcementService.createAnnouncement(
        title: 'Water Maintenance',
        description: 'Water will be cut tomorrow from 9 AM to 2 PM.',
      );

      expect(announcementId.isNotEmpty, true);

      final snapshot = await fakeFirestore.collection('announcements').get();

      expect(snapshot.docs.length, 1);

      final data = snapshot.docs.first.data();

      expect(data['title'], 'Water Maintenance');
      expect(
        data['description'],
        'Water will be cut tomorrow from 9 AM to 2 PM.',
      );
      expect(data['content'], 'Water will be cut tomorrow from 9 AM to 2 PM.');
      expect(data['createdByUid'], 'admin-1');
      expect(data['isActive'], true);
      expect(data.containsKey('createdAt'), true);
      expect(data.containsKey('updatedAt'), true);
    });

    test('createAnnouncement throws error when admin is not logged in',
        () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final announcementService = AnnouncementService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        announcementService.createAnnouncement(
          title: 'Test',
          description: 'Test description',
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('createAnnouncement throws error when title is empty', () async {
      final mockUser = MockUser(
        uid: 'admin-1',
        email: 'admin@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final announcementService = AnnouncementService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        announcementService.createAnnouncement(
          title: '',
          description: 'Valid description',
        ),
        throwsArgumentError,
      );
    });

    test('createAnnouncement throws error when description is empty', () async {
      final mockUser = MockUser(
        uid: 'admin-1',
        email: 'admin@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final announcementService = AnnouncementService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        announcementService.createAnnouncement(
          title: 'Valid title',
          description: '',
        ),
        throwsArgumentError,
      );
    });
    /////
  test('getActiveAnnouncementsStream returns only active announcements', () async {
  final mockUser = MockUser(
    uid: 'admin-1',
    email: 'admin@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  final announcementService = AnnouncementService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  await fakeFirestore.collection('announcements').add({
    'title': 'Active announcement',
    'description': 'This should appear.',
    'content': 'This should appear.',
    'createdByUid': 'admin-1',
    'isActive': true,
  });

  await fakeFirestore.collection('announcements').add({
    'title': 'Inactive announcement',
    'description': 'This should not appear.',
    'content': 'This should not appear.',
    'createdByUid': 'admin-1',
    'isActive': false,
  });

  final announcements =
      await announcementService.getActiveAnnouncementsStream().first;

  expect(announcements.length, 1);
  expect(announcements.first['title'], 'Active announcement');
  expect(announcements.first['isActive'], true);
});
/////
  });
}
