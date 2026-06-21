import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/password_service.dart';

void main() {
  group('PasswordService', () {
    test('changePassword validates and calls password change handler', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      bool handlerCalled = false;

      final passwordService = PasswordService(
        auth: mockAuth,
        passwordChangeHandler: (user, currentPassword, newPassword) async {
          handlerCalled = true;

          expect(user.uid, 'user-1');
          expect(currentPassword, 'oldPassword123');
          expect(newPassword, 'newPassword123');
        },
      );

      await passwordService.changePassword(
        currentPassword: 'oldPassword123',
        newPassword: 'newPassword123',
        confirmPassword: 'newPassword123',
      );

      expect(handlerCalled, true);
    });

    test('changePassword throws error when user is not logged in', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);

      final passwordService = PasswordService(auth: mockAuth);

      await expectLater(
        passwordService.changePassword(
          currentPassword: 'oldPassword123',
          newPassword: 'newPassword123',
          confirmPassword: 'newPassword123',
        ),
        throwsA(isA<firebase_auth.FirebaseAuthException>()),
      );
    });

    test('changePassword throws error when new password is too short', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final passwordService = PasswordService(auth: mockAuth);

      await expectLater(
        passwordService.changePassword(
          currentPassword: 'oldPassword123',
          newPassword: '123',
          confirmPassword: '123',
        ),
        throwsArgumentError,
      );
    });

    test('changePassword throws error when passwords do not match', () async {
      final mockUser = MockUser(
        uid: 'user-1',
        email: 'user@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final passwordService = PasswordService(auth: mockAuth);

      await expectLater(
        passwordService.changePassword(
          currentPassword: 'oldPassword123',
          newPassword: 'newPassword123',
          confirmPassword: 'differentPassword123',
        ),
        throwsArgumentError,
      );
    });
  });
}