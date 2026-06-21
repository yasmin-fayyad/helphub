import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/system_settings_service.dart';
void main() {
  group('SystemSettingsService', () {
    test('getSystemSettings returns defaults when document does not exist',
        () async {
      final fakeFirestore = FakeFirebaseFirestore();

      final service = SystemSettingsService(
        firestore: fakeFirestore,
      );

      final settings = await service.getSystemSettings();

      expect(settings['maintenanceMode'], false);
      expect(settings['allowNewReports'], true);
      expect(settings['allowNewRegistrations'], true);
    });

    test('updateSystemSetting saves setting in Firestore', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      final service = SystemSettingsService(
        firestore: fakeFirestore,
      );

      await service.updateSystemSetting(
        key: 'maintenanceMode',
        value: true,
      );

      final doc = await fakeFirestore
          .collection('systemSettings')
          .doc('general')
          .get();

      final data = doc.data()!;

      expect(data['maintenanceMode'], true);
      expect(data.containsKey('updatedAt'), true);
    });

    test('getSystemSettings returns saved settings', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      await fakeFirestore.collection('systemSettings').doc('general').set({
        'maintenanceMode': true,
        'allowNewReports': false,
        'allowNewRegistrations': false,
      });

      final service = SystemSettingsService(
        firestore: fakeFirestore,
      );

      final settings = await service.getSystemSettings();

      expect(settings['maintenanceMode'], true);
      expect(settings['allowNewReports'], false);
      expect(settings['allowNewRegistrations'], false);
    });

    test('updateSystemSetting throws error for invalid key', () async {
      final fakeFirestore = FakeFirebaseFirestore();

      final service = SystemSettingsService(
        firestore: fakeFirestore,
      );

      await expectLater(
        service.updateSystemSetting(
          key: 'wrongKey',
          value: true,
        ),
        throwsArgumentError,
      );
    });
  });
}