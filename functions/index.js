// استيراد Firebase Functions
const functions = require("firebase-functions");

// استيراد Firebase Admin
const admin = require("firebase-admin");

// تهيئة Firebase Admin
admin.initializeApp();

// إرسال Push Notification عند إضافة إشعار جديد
exports.sendNotification = functions.firestore
    .document("notifications/{notificationId}")
    .onCreate(async (snapshot, context) => {
      // جلب بيانات الإشعار
      const notification = snapshot.data();

      // جلب المستخدم المستهدف
      const userId = notification.userId;

      // إذا لم يوجد مستخدم نخرج
      if (!userId) {
        return null;
      }

      // جلب بيانات المستخدم
      const userDoc = await admin.firestore()
          .collection("users")
          .doc(userId)
          .get();

      // التأكد من وجود المستخدم
      if (!userDoc.exists) {
        return null;
      }

      // جلب FCM Token
      const token = userDoc.data().fcmToken;

      // التأكد من وجود Token
      if (!token) {
        return null;
      }

      // إنشاء الإشعار
      const payload = {
        notification: {
          title: notification.title || "HelpHub",
          body: notification.message || "",
        },
      };

      // إرسال الإشعار
      return admin.messaging().send({
        token: token,
        notification: payload.notification,
      });
    });
