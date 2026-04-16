import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart'; 
import '../provider/auth_provider.dart';
import 'home_page.dart';
import '../utils/responsive.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  String userType = "user";
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ✅ دالة التسجيل بواسطة جوجل (تتم هنا في صفحة Register)
  void _signInWithGoogle() async {
    setState(() => isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      final userCredential = await auth.signInWithGoogle();

      if (userCredential != null && mounted) {
        // فحص هل المستخدم موجود مسبقاً في Firestore
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (!userDoc.exists) {
          // مستخدم جديد -> لازم يختار نوع الحساب أولاً من الدايلوج
          if (mounted) {
            _showUserTypeSelectionDialog(context, userCredential.user!);
          }
        } else {
          // مستخدم قديم -> جلب بياناته وتحديث الـ Provider
          final data = userDoc.data() as Map<String, dynamic>;
          if (mounted) {
            context.read<AuthProvider>().setUser(
                  data['name'] ?? "مستخدم",
                  data['userType'] ?? "user",
                  data['email'] ?? "",
                );
            _navigateToHome();
          }
        }
      }
    } catch (e) {
      _showErrorSnackBar("حدث خطأ أثناء الاتصال بجوجل");
      print("Google Auth Error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ✅ دالة إظهار اختيار نوع الحساب لمستخدمي جوجل الجدد
  void _showUserTypeSelectionDialog(BuildContext context, fb.User user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("مرحباً بك في إطعام", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("اختر نوع الحساب لإكمال التسجيل", textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          _dialogButton("مطعم", () => _finishGoogleSignUp(user, "restaurant")),
          _dialogButton("جهة خيرية", () => _finishGoogleSignUp(user, "charity")),
          _dialogButton("متبرع", () => _finishGoogleSignUp(user, "donor")),
        ],
      ),
    );
  }

  Widget _dialogButton(String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff1b5e20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // ✅ حفظ بيانات مستخدم جوجل في Firestore بعد اختيار النوع
  void _finishGoogleSignUp(fb.User user, String type) async {
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': user.displayName ?? "مستخدم جوجل",
      'email': user.email,
      'userType': type,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      context.read<AuthProvider>().setUser(user.displayName ?? "مستخدم جوجل", type, user.email ?? "");
      Navigator.pop(context); // إغلاق الدايلوج
      _navigateToHome();
    }
  }

  // ✅ دالة التسجيل التقليدي (إيميل وباسورد)
  void register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      try {
        final userCredential = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

        await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'userType': userType,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          context.read<AuthProvider>().setUser(nameController.text.trim(), userType, emailController.text.trim());
          _navigateToHome();
        }
      } on fb.FirebaseAuthException catch (e) {
        _showErrorSnackBar(_getAuthErrorMessage(e.code));
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
    }
  }

  void _navigateToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'weak-password': return "كلمة المرور ضعيفة جداً";
      case 'email-already-in-use': return "هذا البريد الإلكتروني مسجل بالفعل";
      default: return "حدث خطأ أثناء إنشاء الحساب";
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textAlign: TextAlign.right), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: Responsive.w(25)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SizedBox(height: Responsive.h(20)),
                      _buildTopIcon(),
                      SizedBox(height: Responsive.h(10)),
                      _buildTitle(),
                      SizedBox(height: Responsive.h(30)),
                      _buildFormContainer(),
                      SizedBox(height: Responsive.h(25)),
                      _buildLoginLink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _backButton(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0d47a1), Color(0xff1b5e20), Color(0xff4caf50)],
        ),
      ),
    );
  }

  Widget _buildTopIcon() {
    return Container(
      padding: EdgeInsets.all(Responsive.w(15)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)
      ),
      child: Icon(Icons.person_add_alt_1_rounded, size: Responsive.sp(60), color: Colors.white)
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text("إنشاء حساب", style: TextStyle(fontSize: Responsive.sp(32), color: Colors.white, fontWeight: FontWeight.bold)),
        Text("سجل بياناتك للانضمام إلى إطعام", style: TextStyle(fontSize: Responsive.sp(15), color: Colors.white.withOpacity(0.7))),
      ],
    );
  }

  Widget _buildFormContainer() {
    return Container(
      padding: EdgeInsets.all(Responsive.w(25)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(Responsive.w(40)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: Responsive.w(30), offset: const Offset(0, 15))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPremiumInput(nameController, "الاسم الكامل", Icons.person_outline_rounded),
          SizedBox(height: Responsive.h(18)),
          _buildPremiumInput(emailController, "البريد الإلكتروني", Icons.alternate_email_rounded),
          SizedBox(height: Responsive.h(18)),
          _buildPremiumInput(passwordController, "كلمة المرور", Icons.lock_outline_rounded, isPass: true),
          SizedBox(height: Responsive.h(25)),
          Text("تسجيل كـ :", style: TextStyle(color: const Color(0xff1b5e20), fontWeight: FontWeight.bold, fontSize: Responsive.sp(16))),
          SizedBox(height: Responsive.h(10)),
          _buildPremiumDropdown(),
          SizedBox(height: Responsive.h(35)),
          _buildPremiumButton(),
          SizedBox(height: Responsive.h(20)),
          _buildOrDivider(),
          SizedBox(height: Responsive.h(20)),
          _buildGoogleButton(),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: Responsive.h(55),
      child: OutlinedButton(
        onPressed: isLoading ? null : _signInWithGoogle,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(18))),
          side: BorderSide(color: Colors.grey.shade300),
          backgroundColor: Colors.white,
        ),
        child: isLoading 
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.green, strokeWidth: 2))
          : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/moaz.png', width: 24), // تأكد من وجود ملف moaz.png في الـ assets
              const SizedBox(width: 14),
              Text("التسجيل بواسطة جوجل", style: TextStyle(color: Colors.black87, fontSize: Responsive.sp(15), fontWeight: FontWeight.bold)),
            ],
          ),
      ),
    );
  }

  Widget _buildPremiumInput(TextEditingController controller, String hint, IconData icon, {bool isPass = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.grey[50]?.withOpacity(0.8), borderRadius: BorderRadius.circular(Responsive.w(18))),
      child: TextFormField(
        controller: controller,
        obscureText: isPass,
        textAlign: TextAlign.right,
        validator: (v) => (v == null || v.isEmpty) ? "هذا الحقل مطلوب" : null,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xff1b5e20)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: Responsive.h(18), horizontal: Responsive.w(20))
        )
      )
    );
  }

  Widget _buildPremiumDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Responsive.w(15)),
      decoration: BoxDecoration(color: Colors.grey[50]?.withOpacity(0.8), borderRadius: BorderRadius.circular(Responsive.w(18))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: userType,
          isExpanded: true,
          items: const [
            DropdownMenuItem(value: "user", child: Text("مستخدم عادي")),
            DropdownMenuItem(value: "donor", child: Text("متبرع فرد")),
            DropdownMenuItem(value: "restaurant", child: Text("مطعم")),
            DropdownMenuItem(value: "hotel", child: Text("فندق / قاعة")),
            DropdownMenuItem(value: "charity", child: Text("جهة خيرية"))
          ],
          onChanged: (v) => setState(() => userType = v!)
        )
      )
    );
  }

  Widget _buildPremiumButton() {
    return Container(
      width: double.infinity,
      height: Responsive.h(60),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.w(20)),
        gradient: const LinearGradient(colors: [Color(0xff1b5e20), Color(0xff4caf50)])
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : register,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
        child: isLoading 
          ? const CircularProgressIndicator(color: Colors.white) 
          : Text("إنشاء الحساب", style: TextStyle(fontSize: Responsive.sp(20), fontWeight: FontWeight.bold, color: Colors.white))
      )
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text("أو من خلال", style: TextStyle(fontSize: Responsive.sp(13), color: Colors.grey))),
        const Expanded(child: Divider())
      ]
    );
  }

  Widget _buildLoginLink() {
    return TextButton(
      onPressed: () => Navigator.pop(context),
      child: const Text("لديك حساب بالفعل؟ سجل دخولك", style: TextStyle(color: Colors.white, decoration: TextDecoration.underline))
    );
  }

  Widget _backButton() {
    return Positioned(
      top: Responsive.h(45),
      left: Responsive.w(20),
      child: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white), onPressed: () => Navigator.pop(context))
    );
  }
}