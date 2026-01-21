import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yones/controller/auth_controller.dart';
import 'package:yones/screens/auth/login_screen.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({Key? key}) : super(key: key);

  final AuthController authController = Get.find<AuthController>();

  // Rx متغيرات لإدارة الحالة
  final RxBool _obscurePassword = true.obs;
  final RxBool _obscureConfirmPassword = true.obs;
  final RxBool _isLoading = false.obs;

  @override
  Widget build(BuildContext context) {
    // ✅ إنشاء الـ TextEditingControllers داخل build
    final usernameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final _formKey = GlobalKey<FormState>();

    return Scaffold(
      backgroundColor: const Color.fromARGB(200, 112, 224, 255),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.music_note,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                "إنشاء حساب جديد",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 40),

              // نموذج التسجيل
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          labelText: 'اسم المستخدم',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال اسم المستخدم';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال البريد الإلكتروني';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 15),

                      Obx(() => TextFormField(
                        controller: passwordController,
                        obscureText: _obscurePassword.value,
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword.value
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              _obscurePassword.toggle();
                            },
                          ),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال كلمة المرور';
                          }
                          return null;
                        },
                      )),
                      SizedBox(height: 15),

                      Obx(() => TextFormField(
                        controller: confirmPasswordController,
                        obscureText: _obscureConfirmPassword.value,
                        decoration: InputDecoration(
                          labelText: 'تأكيد كلمة المرور',
                          prefixIcon: Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword.value
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              _obscureConfirmPassword.toggle();
                            },
                          ),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء تأكيد كلمة المرور';
                          }
                          if (value != passwordController.text) {
                            return 'كلمات المرور غير متطابقة';
                          }
                          return null;
                        },
                      )),
                      SizedBox(height: 25),

                      Obx(() => _isLoading.value
                          ? SizedBox(
                        height: 50,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                          : SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              _isLoading.value = true;

                              final success = await authController.register(
                                usernameController.text.trim(),
                                emailController.text.trim(),
                                passwordController.text,
                              );

                              _isLoading.value = false;

                              if (success) {
                                Get.snackbar(
                                  'تم التسجيل بنجاح',
                                  'مرحباً ${usernameController.text.trim()}',
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                );

                                Future.delayed(Duration(milliseconds: 500), () {
                                  Get.offAll(() => LoginScreen());
                                });
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            const Color.fromARGB(200, 112, 224, 255),
                          ),
                          child: Text(
                            'إنشاء حساب',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      )),
                      SizedBox(height: 20),

                      TextButton(
                        onPressed: () {
                          Get.offAll(() => LoginScreen());
                        },
                        child: Text(
                          'لديك حساب بالفعل؟ سجل الدخول',
                          style: TextStyle(
                            color: const Color.fromARGB(200, 112, 224, 255),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}