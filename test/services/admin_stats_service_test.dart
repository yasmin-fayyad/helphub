import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/admin_stats_service.dart';
void main() {
  group('AdminStatsService', () {
    test('getDashboardStats returns correct user and report counts', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('users').doc('resident-1').set({
        'fullName': 'Resident User',
        'email': 'resident@example.com',
        'role': 'resident',
      });

      await fakeFirestore.collection('users').doc('employee-1').set({
        'fullName': 'Employee User',
        'email': 'employee@example.com',
        'role': 'employee',
      });

      await fakeFirestore.collection('users').doc('maintenance-1').set({
        'fullName': 'Maintenance User',
        'email': 'maintenance@example.com',
        'role': 'maintenance',
        'department': 'electrical',
      });

      await fakeFirestore.collection('users').doc('admin-1').set({
        'fullName': 'Admin User',
        'email': 'admin@example.com',
        'role': 'admin',
      });

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'status': 'underReview',
      });

      await fakeFirestore.collection('reports').doc('report-2').set({
        'title': 'Road issue',
        'status': 'assigned',
      });

      await fakeFirestore.collection('reports').doc('report-3').set({
        'title': 'Water issue',
        'status': 'inProgress',
      });

      await fakeFirestore.collection('reports').doc('report-4').set({
        'title': 'Resolved issue',
        'status': 'resolved',
      });

      await fakeFirestore.collection('announcements').doc('announcement-1').set({
        'title': 'Water Maintenance Notice',
        'content': 'Water will be cut tomorrow.',
        'isActive': true,
      });

      final statsService = AdminStatsService(firestore: fakeFirestore);

      final stats = await statsService.getDashboardStats();

      expect(stats['totalUsers'], 4);
      expect(stats['residents'], 1);
      expect(stats['employees'], 1);
      expect(stats['maintenance'], 1);
      expect(stats['admins'], 1);

      expect(stats['totalReports'], 4);
      expect(stats['pending'], 1);
      expect(stats['assigned'], 1);
      expect(stats['inProgress'], 1);
      expect(stats['resolved'], 1);

      expect(stats['announcements'], 1);
    });
  });
}