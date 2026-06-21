import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/support_service.dart';

void main() {
  group('SupportService', () {
    test('createSupportTicket creates support ticket in Firestore', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final supportService = SupportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final ticketId = await supportService.createSupportTicket(
        role: 'resident',
        category: 'report_problem',
        subject: 'App issue',
        message: 'The report page is not working.',
        contactEmail: 'user@example.com',
      );

      expect(ticketId.isNotEmpty, true);

      final snapshot =
          await fakeFirestore.collection('supportTickets').get();

      expect(snapshot.docs.length, 1);

      final data = snapshot.docs.first.data();

      expect(data['userId'], 'user-1');
      expect(data['userEmail'], 'user@example.com');
      expect(data['role'], 'resident');
      expect(data['category'], 'report_problem');
      expect(data['subject'], 'App issue');
      expect(data['message'], 'The report page is not working.');
      expect(data['contactEmail'], 'user@example.com');
      expect(data['status'], 'open');
      expect(data.containsKey('createdAt'), true);
      expect(data.containsKey('updatedAt'), true);
    });

    test('createSupportTicket throws error when user is not logged in',
        () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final supportService = SupportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        supportService.createSupportTicket(
          role: 'resident',
          category: 'contact',
          subject: 'Need help',
          message: 'Please contact me.',
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('createSupportTicket throws error when subject is empty', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final supportService = SupportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        supportService.createSupportTicket(
          role: 'resident',
          category: 'contact',
          subject: '',
          message: 'Valid message.',
        ),
        throwsArgumentError,
      );
    });

    test('createSupportTicket throws error when message is empty', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final supportService = SupportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        supportService.createSupportTicket(
          role: 'resident',
          category: 'contact',
          subject: 'Valid subject',
          message: '',
        ),
        throwsArgumentError,
      );
    });
  });
}