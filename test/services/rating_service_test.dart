import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/rating_service.dart';


void main() {
  group('RatingService', () {
    test('rateReport creates rating and updates resolved report', () async {
      final mockUser = MockUser(
        uid: 'resident-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'description': 'Streetlight was fixed.',
        'residentId': 'resident-1',
        'status': 'resolved',
        'isRated': false,
      });

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await ratingService.rateReport(
        reportId: 'report-1',
        rating: 5,
        comment: 'Excellent service.',
      );

      final ratingDoc =
          await fakeFirestore.collection('ratings').doc('report-1').get();

      expect(ratingDoc.exists, true);

      final ratingData = ratingDoc.data()!;

      expect(ratingData['reportId'], 'report-1');
      expect(ratingData['residentId'], 'resident-1');
      expect(ratingData['rating'], 5);
      expect(ratingData['comment'], 'Excellent service.');
      expect(ratingData.containsKey('createdAt'), true);

      final reportDoc =
          await fakeFirestore.collection('reports').doc('report-1').get();

      final reportData = reportDoc.data()!;

      expect(reportData['rating'], 5);
      expect(reportData['ratingComment'], 'Excellent service.');
      expect(reportData['isRated'], true);
      expect(reportData.containsKey('ratedAt'), true);
    });

    test('rateReport throws error when user is not logged in', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        ratingService.rateReport(
          reportId: 'report-1',
          rating: 5,
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('rateReport throws error when rating is outside 1 to 5', () async {
      final mockUser = MockUser(
        uid: 'resident-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        ratingService.rateReport(
          reportId: 'report-1',
          rating: 6,
        ),
        throwsArgumentError,
      );
    });

    test('rateReport throws error when report is not resolved', () async {
      final mockUser = MockUser(
        uid: 'resident-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'residentId': 'resident-1',
        'status': 'inProgress',
      });

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        ratingService.rateReport(
          reportId: 'report-1',
          rating: 5,
        ),
        throwsArgumentError,
      );
    });

    test('rateReport throws error when current user is not report owner',
        () async {
      final mockUser = MockUser(
        uid: 'resident-2',
        email: 'other@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'residentId': 'resident-1',
        'status': 'resolved',
      });

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        ratingService.rateReport(
          reportId: 'report-1',
          rating: 5,
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('rateReport throws error when report is already rated', () async {
      final mockUser = MockUser(
        uid: 'resident-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'residentId': 'resident-1',
        'status': 'resolved',
      });

      await fakeFirestore.collection('ratings').doc('report-1').set({
        'reportId': 'report-1',
        'residentId': 'resident-1',
        'rating': 4,
      });

      final ratingService = RatingService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await expectLater(
        ratingService.rateReport(
          reportId: 'report-1',
          rating: 5,
        ),
        throwsArgumentError,
      );
    });
  });
}