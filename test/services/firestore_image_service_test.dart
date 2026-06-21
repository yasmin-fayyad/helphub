import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/firestore_image_service.dart';

void main() {
  group('FirestoreImageService', () {
    test('saveReportImage stores image and updates report document', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('reports').doc('report-1').set({
        'title': 'Broken street light',
        'residentId': 'user-1',
      });

      final service = FirestoreImageService(
        firestore: fakeFirestore,
      );

      final imageBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

      final imageId = await service.saveReportImage(
        reportId: 'report-1',
        userId: 'user-1',
        imageBytes: imageBytes,
      );

      expect(imageId.isNotEmpty, true);

      final imageDoc =
          await fakeFirestore.collection('reportImages').doc(imageId).get();

      expect(imageDoc.exists, true);

      final imageData = imageDoc.data()!;

      expect(imageData['reportId'], 'report-1');
      expect(imageData['userId'], 'user-1');
      expect(imageData['contentType'], 'image/jpeg');
      expect(imageData.containsKey('imageBytes'), true);

      final reportDoc =
          await fakeFirestore.collection('reports').doc('report-1').get();

      final reportData = reportDoc.data()!;

      expect(reportData['hasImage'], true);
      expect(reportData['reportImageId'], imageId);
      expect(reportData.containsKey('updatedAt'), true);
    });

    test('getReportImageBytes returns saved image bytes', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      final service = FirestoreImageService(
        firestore: fakeFirestore,
      );

      final imageBytes = Uint8List.fromList([10, 20, 30]);

      final imageId = await service.saveReportImage(
        reportId: 'report-1',
        userId: 'user-1',
        imageBytes: imageBytes,
      );

      final loadedBytes = await service.getReportImageBytes(
        imageId: imageId,
      );

      expect(loadedBytes, imageBytes);
    });

    test('saveReportImage throws error when image is empty', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      final service = FirestoreImageService(
        firestore: fakeFirestore,
      );

      await expectLater(
        service.saveReportImage(
          reportId: 'report-1',
          userId: 'user-1',
          imageBytes: Uint8List.fromList([]),
        ),
        throwsArgumentError,
      );
    });
  });
}