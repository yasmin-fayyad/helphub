import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apphelphub/services/report_service.dart';

void main() {
  group('ReportService', () {
    test('createReport saves report in Firestore for logged-in resident',
        () async {
      final mockUser = MockUser(
        uid: 'resident-1',
        email: 'resident@example.com',
      );

      final mockAuth = MockFirebaseAuth(
        mockUser: mockUser,
        signedIn: true,
      );

      final fakeFirestore = FakeFirebaseFirestore();

      final reportService = ReportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      final reportId = await reportService.createReport(
        title: 'Broken streetlight',
        description: 'The streetlight near my house is not working.',
        locationText: '32.2211, 35.2544',
      );

      expect(reportId.isNotEmpty, true);

      final reportsSnapshot =
          await fakeFirestore.collection('reports').get();

      expect(reportsSnapshot.docs.length, 1);

      final reportData = reportsSnapshot.docs.first.data();

      expect(reportData['title'], 'Broken streetlight');
      expect(
        reportData['description'],
        'The streetlight near my house is not working.',
      );
      expect(reportData['locationText'], '32.2211, 35.2544');
      expect(reportData['status'], 'underReview');
      expect(reportData['priority'], 'medium');
      expect(reportData['residentId'], 'resident-1');
    });

    test('createReport throws error when user is not logged in', () async {
      final mockAuth = MockFirebaseAuth(signedIn: false);
      final fakeFirestore = FakeFirebaseFirestore();

      final reportService = ReportService(
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      expect(
        () => reportService.createReport(
          title: 'Pothole',
          description: 'There is a pothole in the street.',
          locationText: 'Nablus',
        ),
        throwsException,
      );
    });


//
test('assignReportToMaintenance creates task and updates report', () async {
  final mockUser = MockUser(
    uid: 'employee-1',
    email: 'employee@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('reports').doc('report-1').set({
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'underReview',
    'priority': 'medium',
    'residentId': 'resident-1',
    'assignedToTeamId': '',
    'assignedToEmployeeId': '',
    'employeeNotes': '',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  final taskId = await reportService.assignReportToMaintenance(
    reportId: 'report-1',
    title: 'Broken streetlight',
    description: 'Streetlight is not working.',
    locationText: 'Nablus',
    maintenanceTeamId: 'electrical',
    priority: 'high',
    employeeNotes: 'Needs urgent repair.',
  );

  expect(taskId.isNotEmpty, true);

  final tasksSnapshot = await fakeFirestore.collection('tasks').get();

  expect(tasksSnapshot.docs.length, 1);

  final taskData = tasksSnapshot.docs.first.data();

  expect(taskData['reportId'], 'report-1');
  expect(taskData['maintenanceTeamId'], 'electrical');
  expect(taskData['priority'], 'high');
  expect(taskData['status'], 'assigned');
  expect(taskData['createdByEmployeeId'], 'employee-1');

  final updatedReport =
      await fakeFirestore.collection('reports').doc('report-1').get();

  final reportData = updatedReport.data()!;

  expect(reportData['assignedToTeamId'], 'electrical');
  expect(reportData['assignedToEmployeeId'], 'employee-1');
  expect(reportData['priority'], 'high');
  expect(reportData['status'], 'assigned');
  expect(reportData['employeeNotes'], 'Needs urgent repair.');
}); 
//
test('getAssignedTasksStream returns only active tasks for current maintenance department',
    () async {
  final mockUser = MockUser(
    uid: 'maintenance-1',
    email: 'maintenance@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('users').doc('maintenance-1').set({
    'fullName': 'Maintenance User',
    'email': 'maintenance@example.com',
    'role': 'maintenance',
    'department': 'electrical',
    'isActive': true,
  });

  await fakeFirestore.collection('tasks').add({
    'reportId': 'report-1',
    'title': 'Electrical task',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'maintenanceTeamId': 'electrical',
    'assignedToUid': '',
    'priority': 'high',
    'status': 'assigned',
    'notes': 'Needs urgent repair.',
    'createdByEmployeeId': 'employee-1',
  });

  await fakeFirestore.collection('tasks').add({
    'reportId': 'report-2',
    'title': 'Completed electrical task',
    'description': 'Already completed.',
    'locationText': 'Nablus',
    'maintenanceTeamId': 'electrical',
    'assignedToUid': 'maintenance-1',
    'priority': 'medium',
    'status': 'completed',
    'notes': '',
    'createdByEmployeeId': 'employee-1',
  });

  await fakeFirestore.collection('tasks').add({
    'reportId': 'report-3',
    'title': 'Road task',
    'description': 'Road issue.',
    'locationText': 'Main Street',
    'maintenanceTeamId': 'road',
    'assignedToUid': '',
    'priority': 'medium',
    'status': 'assigned',
    'notes': '',
    'createdByEmployeeId': 'employee-1',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  final tasks = await reportService.getAssignedTasksStream().first;

  expect(tasks.length, 1);
  expect(tasks.first['title'], 'Electrical task');
  expect(tasks.first['maintenanceTeamId'], 'electrical');
  expect(tasks.first['status'], 'assigned');
});
//
test('completeMaintenanceTask completes task and resolves report', () async {
  final mockUser = MockUser(
    uid: 'maintenance-1',
    email: 'maintenance@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('tasks').doc('task-1').set({
    'reportId': 'report-1',
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'inProgress',
    'assignedToUid': 'maintenance-1',
  });

  await fakeFirestore.collection('reports').doc('report-1').set({
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'inProgress',
    'residentId': 'resident-1',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  await reportService.completeMaintenanceTask(
    taskId: 'task-1',
    reportId: 'report-1',
    completionImagePath: '/local/path/photo.jpg',
  );

  final updatedTask =
      await fakeFirestore.collection('tasks').doc('task-1').get();

  final taskData = updatedTask.data()!;

  expect(taskData['status'], 'completed');
  expect(taskData['completedByUid'], 'maintenance-1');
  expect(taskData['completionImagePath'], '/local/path/photo.jpg');
  expect(taskData.containsKey('completedAt'), true);

  final updatedReport =
      await fakeFirestore.collection('reports').doc('report-1').get();

  final reportData = updatedReport.data()!;

  expect(reportData['status'], 'resolved');
  expect(reportData.containsKey('resolvedAt'), true);
});
//

test('getMyReportsStream returns only reports for current resident', () async {
  final mockUser = MockUser(
    uid: 'resident-1',
    email: 'resident@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('reports').add({
    'title': 'My report',
    'description': 'This report belongs to resident-1',
    'locationText': 'Nablus',
    'status': 'underReview',
    'priority': 'medium',
    'residentId': 'resident-1',
  });

  await fakeFirestore.collection('reports').add({
    'title': 'Other report',
    'description': 'This report belongs to another resident',
    'locationText': 'Ramallah',
    'status': 'underReview',
    'priority': 'medium',
    'residentId': 'resident-2',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  final reports = await reportService.getMyReportsStream().first;

  expect(reports.length, 1);
  expect(reports.first['title'], 'My report');
  expect(reports.first['residentId'], 'resident-1');
});


  });
//
test('confirmMaintenanceArrival updates task and report status', () async {
  final mockUser = MockUser(
    uid: 'maintenance-1',
    email: 'maintenance@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('tasks').doc('task-1').set({
    'reportId': 'report-1',
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'maintenanceTeamId': 'electrical',
    'assignedToUid': '',
    'priority': 'high',
    'status': 'assigned',
  });

  await fakeFirestore.collection('reports').doc('report-1').set({
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'assigned',
    'priority': 'high',
    'residentId': 'resident-1',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  await reportService.confirmMaintenanceArrival(
    taskId: 'task-1',
    reportId: 'report-1',
    arrivalLocation: '32.1, 35.2',
  );

  final updatedTask =
      await fakeFirestore.collection('tasks').doc('task-1').get();

  final taskData = updatedTask.data()!;

  expect(taskData['status'], 'inProgress');
  expect(taskData['assignedToUid'], 'maintenance-1');
  expect(taskData['arrivalLocation'], '32.1, 35.2');
  expect(taskData.containsKey('arrivalConfirmedAt'), true);

  final updatedReport =
      await fakeFirestore.collection('reports').doc('report-1').get();

  final reportData = updatedReport.data()!;

  expect(reportData['status'], 'inProgress');
  expect(reportData.containsKey('updatedAt'), true);
}); 
//
  test('getAllReportsStream returns all submitted reports for employee dashboard',
    () async {
  final mockUser = MockUser(
    uid: 'employee-1',
    email: 'employee@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('reports').add({
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'underReview',
    'priority': 'medium',
    'residentId': 'resident-1',
  });

  await fakeFirestore.collection('reports').add({
    'title': 'Pothole',
    'description': 'Large pothole near school.',
    'locationText': 'Main Street',
    'status': 'inProgress',
    'priority': 'high',
    'residentId': 'resident-2',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  final reports = await reportService.getAllReportsStream().first;

  expect(reports.length, 2);

  final titles = reports.map((report) => report['title']).toList();

  expect(titles.contains('Broken streetlight'), true);
  expect(titles.contains('Pothole'), true);
});

test('updateReportStatus updates report status and employee notes', () async {
  final mockUser = MockUser(
    uid: 'employee-1',
    email: 'employee@example.com',
  );

  final mockAuth = MockFirebaseAuth(
    mockUser: mockUser,
    signedIn: true,
  );

  final fakeFirestore = FakeFirebaseFirestore();

  await fakeFirestore.collection('reports').doc('report-1').set({
    'title': 'Broken streetlight',
    'description': 'Streetlight is not working.',
    'locationText': 'Nablus',
    'status': 'underReview',
    'priority': 'medium',
    'residentId': 'resident-1',
    'employeeNotes': '',
    'assignedToEmployeeId': '',
  });

  final reportService = ReportService(
    auth: mockAuth,
    firestore: fakeFirestore,
  );

  await reportService.updateReportStatus(
    reportId: 'report-1',
    status: 'inProgress',
    employeeNotes: 'Reviewed by municipality employee.',
  );

  final updatedDoc =
      await fakeFirestore.collection('reports').doc('report-1').get();

  final data = updatedDoc.data()!;

  expect(data['status'], 'inProgress');
  expect(data['employeeNotes'], 'Reviewed by municipality employee.');
  expect(data['assignedToEmployeeId'], 'employee-1');
  expect(data.containsKey('updatedAt'), true);
});
} 
