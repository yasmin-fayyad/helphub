
import 'package:cloud_firestore/cloud_firestore.dart';
class NotificationService {
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  Future<void> createNotification({
    required String title,
    required String message,
    required String userId,
    required String type,
    String? relatedId,
  }) async {
    await firestore
        .collection('notifications')
        .add({
      'title': title,
      'message': message,
      'userId': userId,
      'type': type,
      'relatedId': relatedId,
      'isRead': false,
      'readAt': null,
      'createdAt':
          FieldValue.serverTimestamp(),
    });
  }
}