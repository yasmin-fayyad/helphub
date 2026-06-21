import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apphelphub/services/admin_ai_insights_service.dart';

void main() {
  group('AdminAiInsightsService', () {
    test('getAiInsightReportsStream returns only AI insight reports', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Water leak',
        'patternDetected': true,
        'priorityEscalated': true,
        'confirmationCount': 2,
      });

      await fakeFirestore.collection('reports').doc('report-2').set({
        'title': 'Normal report',
        'patternDetected': false,
        'priorityEscalated': false,
        'confirmationCount': 0,
      });

      final service = AdminAiInsightsService(
        firestore: fakeFirestore,
      );

      final reports = await service.getAiInsightReportsStream().first;

      expect(reports.length, 1);
      expect(reports.first['id'], 'report-1');
      expect(reports.first['title'], 'Water leak');
    });

    test('countEscalatedReports counts escalated reports', () {
      final fakeFirestore = FakeFirebaseFirestore();

final service = AdminAiInsightsService(
  firestore: fakeFirestore,
);
      final reports = [
        {'priorityEscalated': true},
        {'priorityEscalated': false},
        {'priorityEscalated': true},
      ];

      final count = service.countEscalatedReports(reports);

      expect(count, 2);
    });

    test('countPatternDetectedReports counts pattern reports', () {
      final fakeFirestore = FakeFirebaseFirestore();

final service = AdminAiInsightsService(
  firestore: fakeFirestore,
);

      final reports = [
        {'patternDetected': true},
        {'patternDetected': false},
        {'patternDetected': true},
      ];

      final count = service.countPatternDetectedReports(reports);

      expect(count, 2);
    });

    test('totalConfirmations returns total confirmation count', () {
      final fakeFirestore = FakeFirebaseFirestore();

final service = AdminAiInsightsService(
  firestore: fakeFirestore,
);

      final reports = [
        {'confirmationCount': 2},
        {'confirmationCount': 1},
        {'confirmationCount': 0},
      ];

      final total = service.totalConfirmations(reports);

      expect(total, 3);
    });
  });
}

