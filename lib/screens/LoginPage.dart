import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart'; 
import '../provider/auth_provider.dart';
import 'home_page.dart';
import 'registerpage.dart'; 
import '../utils/responsive.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isLoading = false; 

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final userCredential = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (userDoc.exists && mounted) {
          final data = userDoc.data()!;
          
          context.read<AuthProvider>().setUser(
            data['name'] ?? "مستخدم",
            data['userType'] ?? "user",
            emailController.text.trim(),
          );

          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const HomePage())
          );
        }
      } on fb.FirebaseAuthException catch (e) {
        String errorMessage = "خطأ في البريد أو كلمة المرور";
        if (e.code == 'user-not-found') {
          errorMessage = "هذا الحساب غير موجود، سجل حساباً جديداً";
        } else if (e.code == 'wrong-password') {
          errorMessage = "كلمة المرور التي أدخلتها غير صحيحة";
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage, textAlign: TextAlign.right),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } catch (e) {
        print("Login Error: $e");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff0d47a1), Color(0xff1b5e20), Color(0xff4caf50)],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: Responsive.w(25)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ✅ التعديل الجديد: إطار ثابت مع صورة مصغرة بالداخل لظهور المعلقة والشوكة
                      Container(
                        width: Responsive.w(120), // عرض الإطار الخارجي
                        height: Responsive.w(120), // ارتفاع الإطار الخارجي
                        decoration: BoxDecoration(
                          color: Colors.white, // خلفية بيضاء لظهور اللوجو بوضوح
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        // الـ Padding هنا هو اللي بيصغر الصورة جوه الإطار
                        padding: EdgeInsets.all(Responsive.w(15)), 
                        child: ClipOval(
                          child: Image.asset(
                            'assets/zezo.jpg',
                            fit: BoxFit.contain, // بيخلي الصورة تظهر كاملة بدون قص
                          ),
                        ),
                      ),
                      SizedBox(height: Responsive.h(15)),
                      Text("إطـ؏ـام", 
                        style: TextStyle(
                          fontSize: Responsive.sp(42), 
                          color: Colors.white, 
                          fontWeight: FontWeight.bold
                        )
                      ),
                      Text("يداً بيد لنشر الخير وحفظ النعمة", 
                        style: TextStyle(
                          fontSize: Responsive.sp(15), 
                          color: Colors.white70
                        )
                      ),
                      SizedBox(height: Responsive.h(40)),

                      Container(
                        padding: EdgeInsets.all(Responsive.w(25)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.94),
                          borderRadius: BorderRadius.circular(Responsive.w(35)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15), 
                              blurRadius: Responsive.w(25), 
                              offset: Offset(0, Responsive.h(10))
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildTextField(
                              controller: emailController, 
                              hint: "البريد الإلكتروني", 
                              icon: Icons.alternate_email_rounded,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'يرجى إدخال البريد';
                                if (!v.contains('@')) return 'البريد الإلكتروني غير صالح';
                                return null;
                              }
                            ),
                            SizedBox(height: Responsive.h(20)),
                            _buildTextField(
                              controller: passwordController, 
                              hint: "كلمة المرور", 
                              icon: Icons.lock_outline_rounded,
                              isPass: _obscurePassword,
                              suffix: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (v) => (v == null || v.length < 6) ? 'كلمة المرور يجب أن تكون 6 أحرف فأكثر' : null
                            ),
                            SizedBox(height: Responsive.h(25)),
                            
                            _buildPremiumLoginButton(_isLoading),
                          ],
                        ),
                      ),
                      SizedBox(height: Responsive.h(35)),
                      _buildRegisterLink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumLoginButton(bool isLoading) {
    return Container(
      width: double.infinity,
      height: Responsive.h(58),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.w(18)),
        gradient: isLoading ? null : const LinearGradient(colors: [Color(0xff1b5e20), Color(0xff4caf50)]),
        color: isLoading ? Colors.grey[400] : null,
        boxShadow: isLoading ? [] : [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : login,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, 
          shadowColor: Colors.transparent, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(18)))
        ),
        child: isLoading 
          ? const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
          : Text("تسجيل الدخول", style: TextStyle(fontSize: Responsive.sp(19), fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, 
    required String hint, 
    required IconData icon, 
    bool isPass = false, 
    Widget? suffix,
    String? Function(String?)? validator
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      textAlign: TextAlign.right,
      validator: validator,
      style: TextStyle(fontSize: Responsive.sp(16)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[500], fontSize: Responsive.sp(14)),
        prefixIcon: Icon(icon, color: const Color(0xff1b5e20), size: Responsive.sp(22)),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(vertical: Responsive.h(18), horizontal: Responsive.w(15)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Responsive.w(18)), borderSide: BorderSide.none),
        errorStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("لا تملك حساباً بعد؟ ", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(14))),
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
          child: Text(
            "انضم إلينا الآن", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: Responsive.sp(14), decoration: TextDecoration.underline)
          ),
        ),
      ],
    );
  }
}