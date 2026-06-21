import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apphelphub/services/report_ai_service.dart';

void main() {
  group('ReportAiService', () {
    test('classifies road report and suggests road team', () async {
      final fakeFirestore = FakeFirebaseFirestore();
      final service = ReportAiService(firestore: fakeFirestore);

      final analysis = await service.analyzeReport(
        title: 'Road pothole',
        description: 'There is a dangerous pothole in the main street.',
      );

      expect(analysis.category, 'road');
      expect(analysis.suggestedTeam, 'road');
      expect(analysis.priority, 'high');
    });

    test('classifies water leak and suggests water team', () async {
      final fakeFirestore = FakeFirebaseFirestore();
      final service = ReportAiService(firestore: fakeFirestore);

      final analysis = await service.analyzeReport(
        title: 'Water leak',
        description: 'There is water leaking from a broken pipe.',
      );

      expect(analysis.category, 'water');
      expect(analysis.suggestedTeam, 'water');
      expect(analysis.priority, 'medium');
    });

    test('classifies electrical issue and suggests electrical team', () async {
      final fakeFirestore = FakeFirebaseFirestore();
      final service = ReportAiService(firestore: fakeFirestore);

      final analysis = await service.analyzeReport(
        title: 'Street light not working',
        description: 'The streetlight is broken at night.',
      );

      expect(analysis.category, 'electrical');
      expect(analysis.suggestedTeam, 'electrical');
      expect(analysis.priority, 'medium');
    });

    test('detects similar reports', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').add({
        'title': 'Road pothole',
        'description': 'Dangerous pothole in main street',
        'locationText': 'Nablus',
        'aiCategory': 'road',
      });

      final service = ReportAiService(firestore: fakeFirestore);

      final analysis = await service.analyzeReport(
        title: 'Pothole in road',
        description: 'There is a pothole in the main street',
        locationText: 'Nablus',
      );

      expect(analysis.similarReportsCount, 1);
    });

    test('saves AI analysis to report document', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken streetlight',
      });

      final service = ReportAiService(firestore: fakeFirestore);

      final analysis = ReportAiAnalysis(
        category: 'electrical',
        priority: 'medium',
        suggestedTeam: 'electrical',
        similarReportsCount: 0,
      );

      await service.saveAnalysisToReport(
        reportId: 'report-1',
        analysis: analysis,
      );

      final doc =
          await fakeFirestore.collection('reports').doc('report-1').get();

      final data = doc.data()!;

      expect(data['aiCategory'], 'electrical');
      expect(data['aiPriority'], 'medium');
      expect(data['aiSuggestedTeam'], 'electrical');
      expect(data['similarReportsCount'], 0);
      expect(data.containsKey('aiAnalyzedAt'), true);
    });
  });
}