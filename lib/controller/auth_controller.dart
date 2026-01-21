import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  // حالة المستخدم - استخدام نفس الأسماء السابقة
  final RxBool isLoggedIn = false.obs;
  final Rx<Map<String, dynamic>> currentUser = Rx<Map<String, dynamic>>({});

  // Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    // تتبع حالة تسجيل الدخول
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        getUserData(user.uid);
      } else {
        isLoggedIn.value = false;
        currentUser.value = {};
      }
    });
  }

  // تسجيل مستخدم جديد
  Future<bool> register(String username, String email, String password) async {
    try {
      // التحقق من المدخلات
      if (username.isEmpty || email.isEmpty || password.isEmpty) {
        Get.snackbar('خطأ', 'جميع الحقول مطلوبة');
        return false;
      }

      if (password.length < 6) {
        Get.snackbar('خطأ', 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');
        return false;
      }

      // إنشاء حساب في Firebase
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) return false;

      // حفظ بيانات المستخدم في Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'username': username,
        'email': email,
        'joinDate': DateTime.now(),
        'profileImage': null,
      });

      // تحديث اسم المستخدم في Firebase
      await user.updateDisplayName(username);

      Get.snackbar('نجاح', 'تم إنشاء الحساب بنجاح');
      return true;
    } catch (e) {
      String error = 'حدث خطأ';
      if (e is FirebaseAuthException) {
        if (e.code == 'email-already-in-use') error = 'البريد مسجل مسبقاً';
        else if (e.code == 'weak-password') error = 'كلمة المرور ضعيفة';
        else if (e.code == 'invalid-email') error = 'البريد غير صالح';
      }
      Get.snackbar('خطأ', error);
      return false;
    }
  }

  // تسجيل الدخول
  Future<bool> login(String email, String password) async {
    try {
      // التحقق من المدخلات
      if (email.isEmpty || password.isEmpty) {
        Get.snackbar('خطأ', 'الرجاء ملء جميع الحقول');
        return false;
      }

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      Get.snackbar('نجاح', 'تم تسجيل الدخول');
      return true;
    } catch (e) {
      String error = 'حدث خطأ';
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found') error = 'المستخدم غير موجود';
        else if (e.code == 'wrong-password') error = 'كلمة المرور خاطئة';
        else if (e.code == 'invalid-email') error = 'البريد غير صالح';
      }
      Get.snackbar('خطأ', error);
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    try {
      await _auth.signOut();
      isLoggedIn.value = false;
      currentUser.value = {};
      Get.offAllNamed('/login');
      Get.snackbar('تم', 'تم تسجيل الخروج');
    } catch (e) {
      print('Logout error: $e');
    }
  }

  // جلب بيانات المستخدم
  Future<void> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        currentUser.value = doc.data()!;
        isLoggedIn.value = true;
      } else {
        // إذا لم توجد البيانات، أنشئها
        final firebaseUser = _auth.currentUser;
        if (firebaseUser != null) {
          await _firestore.collection('users').doc(uid).set({
            'uid': uid,
            'username': firebaseUser.displayName ?? 'User',
            'email': firebaseUser.email ?? '',
            'joinDate': DateTime.now(),
            'profileImage': null,
          });
          getUserData(uid); // إعادة جلب البيانات
        }
      }
    } catch (e) {
      print('خطأ في جلب البيانات: $e');
    }
  }

  // تحديث الملف الشخصي - محدثة لدعم التغييرات القديمة
  Future<bool> updateProfile(String username, {String? newPassword}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('خطأ', 'لم يتم العثور على مستخدم');
        return false;
      }

      // تحديث اسم المستخدم في Firebase Auth
      await user.updateDisplayName(username);

      // تحديث في Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'username': username,
        'updatedAt': DateTime.now(),
      });

      // تحديث كلمة المرور إذا تم توفيرها
      if (newPassword != null && newPassword.isNotEmpty) {
        if (newPassword.length < 6) {
          Get.snackbar('خطأ', 'كلمة المرور يجب أن تكون 6 أحرف على الأقل');
          return false;
        }
        await user.updatePassword(newPassword);
        await _firestore.collection('users').doc(user.uid).update({
          'passwordUpdated': DateTime.now(),
        });
      }

      // تحديث البيانات المحلية
      currentUser.value['username'] = username;

      Get.snackbar('نجاح', 'تم تحديث الملف الشخصي');
      return true;
    } catch (e) {
      String error = 'حدث خطأ';
      if (e is FirebaseAuthException) {
        if (e.code == 'requires-recent-login') {
          error = 'يجب إعادة تسجيل الدخول لتحديث كلمة المرور';
        }
      }
      Get.snackbar('خطأ', error);
      return false;
    }
  }

  // إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      Get.snackbar('نجاح', 'تم إرسال رابط إعادة التعيين');
    } catch (e) {
      String error = 'حدث خطأ';
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found') error = 'البريد غير مسجل';
      }
      Get.snackbar('خطأ', error);
    }
  }

  // ⭐ دالة بديلة للـ findUserByEmail (للتطابق مع الكود القديم)
  Future<Map<String, dynamic>?> findUserByEmail(String email) async {
    try {
      final query = await _firestore.collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first.data();
      }
      return null;
    } catch (e) {
      print('Error finding user: $e');
      return null;
    }
  }

  // ⭐ دالة للوصول إلى البيانات بطريقة تتوافق مع الكود القديم
  String get username => currentUser.value['username'] ?? 'مستخدم';
  String get email => currentUser.value['email'] ?? '';
  String? get profileImage => currentUser.value['profileImage'];
  DateTime? get joinDate {
    final date = currentUser.value['joinDate'];
    if (date is Timestamp) return date.toDate();
    if (date is DateTime) return date;
    return null;
  }

  // ⭐ دالة للحصول على مفتاح المستخدم (للتطابق مع الكود القديم)
  String getKeyForUser() {
    return _auth.currentUser?.uid ?? '';
  }

  // ⭐ دالة للحصول على جميع المستخدمين (للتطوير)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final query = await _firestore.collection('users').get();
      return query.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }

  // الحصول على المستخدم الحالي من Firebase
  User? get firebaseUser => _auth.currentUser;
}