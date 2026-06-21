import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/admin_report_service.dart';

void main() {
  group('AdminReportService', () {
    test('getAllReportsStream returns reports with document ids', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
        'description': 'Streetlight is not working.',
        'locationText': 'Nablus',
        'status': 'resolved',
        'residentId': 'resident-1',
      });

      await fakeFirestore.collection('reports').doc('report-2').set({
        'title': 'Road issue',
        'description': 'Pothole in main street.',
        'locationText': 'Main Street',
        'status': 'assigned',
        'residentId': 'resident-2',
      });

      final service = AdminReportService(firestore: fakeFirestore);

      final reports = await service.getAllReportsStream().first;

      expect(reports.length, 2);
      expect(reports.any((report) => report['id'] == 'report-1'), true);
      expect(reports.any((report) => report['id'] == 'report-2'), true);
      expect(reports.any((report) => report['title'] == 'Broken streetlight'), true);
    });
  });
}