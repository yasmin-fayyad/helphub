import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/auth_service.dart';

void main() {
  group('AuthService', () {
    test('registerResident creates Firebase user and Firestore user document',
        () async {
      final mockAuth = MockFirebaseAuth();
      final fakeFirestore = FakeFirebaseFirestore();

      final authService = AuthService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      await authService.registerResident(
        fullName: 'Test User',
        email: 'test@example.com',
        password: '123456',
      );

      final uid = mockAuth.currentUser!.uid;

      final userDoc = await fakeFirestore.collection('users').doc(uid).get();

      expect(userDoc.exists, true);
      expect(userDoc.data()!['fullName'], 'Test User');
      expect(userDoc.data()!['email'], 'test@example.com');
      expect(userDoc.data()!['role'], 'resident');
      expect(userDoc.data()!['isActive'], true);
    });

    test('loginAndGetRole returns resident when user document does not exist',
        () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final authService = AuthService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final role = await authService.loginAndGetRole(
        email: 'resident@example.com',
        password: '123456',
      );

      expect(role, 'resident');

      final userDoc = await fakeFirestore.collection('users').doc('user-1').get();

      expect(userDoc.exists, true);
      expect(userDoc.data()!['role'], 'resident');
    });

    test('loginAndGetRole returns role from Firestore when user document exists',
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

      await fakeFirestore.collection('users').doc('admin-1').set({
        'fullName': 'Admin User',
        'email': 'admin@example.com',
        'role': 'admin',
        'isActive': true,
      });

      final authService = AuthService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final role = await authService.loginAndGetRole(
        email: 'admin@example.com',
        password: '123456',
      );

      expect(role, 'admin');
    });
  });
}