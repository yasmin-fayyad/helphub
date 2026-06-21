import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/user_service.dart';

void main() {
  group('UserService', () {
    test('updateUserRoleAndDepartment updates user to maintenance with department',
        () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-1').set({
        'fullName': 'Maintenance User',
        'email': 'maintenance@example.com',
        'role': 'resident',
        'department': '',
        'isActive': true,
      });

      final userService = UserService(firestore: fakeFirestore);

      await userService.updateUserRoleAndDepartment(
        userId: 'user-1',
        role: 'maintenance',
        department: 'electrical',
      );

      final updatedUser =
          await fakeFirestore.collection('users').doc('user-1').get();

      final data = updatedUser.data()!;

      expect(data['role'], 'maintenance');
      expect(data['department'], 'electrical');
      expect(data.containsKey('updatedAt'), true);
    });

    test('updateUserRoleAndDepartment clears department for non-maintenance role',
        () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-2').set({
        'fullName': 'Employee User',
        'email': 'employee@example.com',
        'role': 'maintenance',
        'department': 'water',
        'isActive': true,
      });

      final userService = UserService(firestore: fakeFirestore);

      await userService.updateUserRoleAndDepartment(
        userId: 'user-2',
        role: 'employee',
      );

      final updatedUser =
          await fakeFirestore.collection('users').doc('user-2').get();

      final data = updatedUser.data()!;

      expect(data['role'], 'employee');
      expect(data['department'], '');
    });

    test('updateUserRoleAndDepartment throws error for invalid maintenance department',
        () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-3').set({
        'fullName': 'Invalid User',
        'email': 'invalid@example.com',
        'role': 'resident',
        'department': '',
        'isActive': true,
      });

      final userService = UserService(firestore: fakeFirestore);

      expect(
        () => userService.updateUserRoleAndDepartment(
          userId: 'user-3',
          role: 'maintenance',
          department: 'cleaning',
        ),
        throwsArgumentError,
      );
    });

    test('getUsersStream returns users with document id', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('user-1').set({
        'fullName': 'Test User',
        'email': 'test@example.com',
        'role': 'resident',
        'department': '',
        'isActive': true,
      });

      final userService = UserService(firestore: fakeFirestore);

      final users = await userService.getUsersStream().first;

      expect(users.length, 1);
      expect(users.first['id'], 'user-1');
      expect(users.first['email'], 'test@example.com');
      expect(users.first['role'], 'resident');
    });
  });
}
