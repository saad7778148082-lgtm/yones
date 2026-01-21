import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yones/controller/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthController authController = Get.find();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // تحديث الحقول عندما تتغير بيانات المستخدم
    authController.currentUser.listen((user) {
      if (user.isNotEmpty) {
        usernameController.text = user['username'] ?? '';
      }
    });

    // تعيين القيم الأولية
    if (authController.currentUser.value.isNotEmpty) {
      usernameController.text = authController.currentUser.value['username'] ?? '';
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الملف الشخصي'),
      ),
      body: Obx(() {
        final user = authController.currentUser.value;

        if (user.isEmpty || !authController.isLoggedIn.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off, size: 80, color: Colors.grey),
                SizedBox(height: 20),
                Text(
                  'لم تقم بتسجيل الدخول بعد',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 10),
                Text(
                  'يرجى تسجيل الدخول لعرض الملف الشخصي',
                  style: TextStyle(color: Colors.grey),
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => Get.offAllNamed('/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(200, 112, 224, 255),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: Text('تسجيل الدخول'),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              // صورة المستخدم
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: const Color.fromARGB(200, 112, 224, 255),
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.camera_alt, size: 20),
                      onPressed: () {
                        Get.snackbar('معلومة', 'ستتوفر هذه الميزة قريباً');
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // معلومات المستخدم
              Text(
                user['username'] ?? 'مستخدم',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                user['email'] ?? '',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 30),

              // نموذج التعديل
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'تعديل المعلومات',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),

                      // اسم المستخدم
                      TextFormField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          labelText: 'اسم المستخدم',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                      ),
                      SizedBox(height: 15),

                      // البريد الإلكتروني (غير قابل للتعديل)
                      TextFormField(
                        initialValue: user['email'] ?? '',
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                      ),
                      SizedBox(height: 15),

                      // كلمة المرور الجديدة
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور الجديدة (اترك فارغاً للحفاظ على الحالية)',
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // تاريخ الانضمام
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات العضوية',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                        SizedBox(width: 10),
                        Text(
                          'تاريخ الانضمام: ${_formatDate(user['joinDate'])}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // زر التحديث
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (usernameController.text.isEmpty) {
                      Get.snackbar('خطأ', 'يرجى إدخال اسم المستخدم');
                      return;
                    }

                    final success = await authController.updateProfile(
                      usernameController.text,
                      newPassword: passwordController.text.isNotEmpty
                          ? passwordController.text
                          : null,
                    );

                    if (success) {
                      passwordController.clear();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(200, 112, 224, 255),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'حفظ التغييرات',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),

              SizedBox(height: 20),
              Divider(),
              SizedBox(height: 10),

              // خيارات إضافية
              _buildOptionTile(
                icon: Icons.favorite,
                color: Colors.red,
                title: 'المفضلة',
                onTap: () {
                  Get.snackbar('معلومة', 'ستتوفر هذه الميزة قريباً');
                },
              ),
              _buildOptionTile(
                icon: Icons.history,
                color: Colors.blue,
                title: 'سجل التشغيل',
                onTap: () {
                  Get.snackbar('معلومة', 'ستتوفر هذه الميزة قريباً');
                },
              ),
              _buildOptionTile(
                icon: Icons.playlist_play,
                color: Colors.green,
                title: 'قوائم التشغيل',
                onTap: () {
                  Get.snackbar('معلومة', 'ستتوفر هذه الميزة قريباً');
                },
              ),
              _buildOptionTile(
                icon: Icons.download,
                color: Colors.orange,
                title: 'التنزيلات',
                onTap: () {
                  Get.snackbar('معلومة', 'ستتوفر هذه الميزة قريباً');
                },
              ),
              _buildOptionTile(
                icon: Icons.logout,
                color: Colors.grey,
                title: 'تسجيل الخروج',
                onTap: () {
                  _showLogoutConfirmation();
                },
              ),
            ],
          ),
        );
      }),
    );
  }

  // دالة مساعدة لعنصر القائمة
  Widget _buildOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  // تنسيق التاريخ
  String _formatDate(dynamic date) {
    try {
      DateTime? dateTime;

      if (date is Timestamp) {
        dateTime = date.toDate();
      } else if (date is DateTime) {
        dateTime = date;
      } else if (date is String) {
        dateTime = DateTime.tryParse(date);
      }

      if (dateTime != null) {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
      return 'غير معروف';
    } catch (e) {
      return 'غير معروف';
    }
  }

  // تأكيد تسجيل الخروج
  void _showLogoutConfirmation() {
    Get.defaultDialog(
      title: 'تأكيد',
      middleText: 'هل أنت متأكد من تسجيل الخروج؟',
      textConfirm: 'نعم',
      textCancel: 'لا',
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        authController.logout();
      },
      onCancel: () {
        Get.back();
      },
    );
  }
}