import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart'; // تأكد أن المجلد اسمه providers وليس provider
import '../models/meal.dart';
import '../utils/responsive.dart';

class ConfirmReservationPage extends StatefulWidget {
  final Meal meal; 

  const ConfirmReservationPage({super.key, required this.meal});

  @override
  State<ConfirmReservationPage> createState() => _ConfirmReservationPageState();
}

class _ConfirmReservationPageState extends State<ConfirmReservationPage> {
  // المتحكمات لنصوص الحقول لضمان سهولة استخراج البيانات
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final notesController = TextEditingController();
  final timeController = TextEditingController();

  bool _isProcessing = false;

  // الدالة المسؤولة عن إتمام عملية الحجز
  void confirm(BuildContext context) async {
    // 1. التحقق من إدخال البيانات الأساسية
    if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("برجاء إدخال اسم المسؤول ورقم التواصل", 
            textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 2. تفعيل مؤشر التحميل
    setState(() => _isProcessing = true);

    try {
      // 3. استدعاء دالة reserveMeal من الـ AuthProvider
      // ملاحظة: تأكد أن الدالة في الـ Provider تستقبل هذه البارامترات
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      bool success = await authProvider.reserveMeal(
            widget.meal,
            nameController.text.trim(),
            phoneController.text.trim(),
            pickupTime: timeController.text.trim(),
            notes: notesController.text.trim(),
          );

      if (success) {
        if (mounted) {
          // 4. في حالة النجاح: إغلاق الصفحة والعودة مع رسالة تأكيد
          Navigator.pop(context); 
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("تم حجز ${widget.meal.title} بنجاح! 🎉", 
                style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold), 
                textAlign: TextAlign.center),
              backgroundColor: const Color(0xff1b5e20),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        throw Exception("فشلت عملية الحجز، ربما الوجبة لم تعد متاحة.");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("حدث خطأ: ${e.toString()}", textAlign: TextAlign.center),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    // تنظيف الذاكرة لضمان أداء التطبيق
    nameController.dispose();
    phoneController.dispose();
    notesController.dispose();
    timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    // مراقبة حالة المستخدم لضمان وجود جلسة نشطة
    final auth = context.watch<AuthProvider>();
    if (auth.userEmail == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // الخلفية المتدرجة للهوية البصرية (نفس ستايل التطبيق)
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
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.all(Responsive.w(20)),
                    child: Column(
                      children: [
                        _buildMealBrief(),
                        SizedBox(height: Responsive.h(20)),
                        _buildFormContainer(),
                        SizedBox(height: Responsive.h(20)),
                        const Text(
                          "تنبيه: سيتم تسجيل بياناتك لدى المطعم لترتيب عملية الاستلام.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Responsive.w(10), vertical: Responsive.h(10)),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            "تأكيد تفاصيل الحجز",
            style: TextStyle(fontSize: Responsive.sp(19), fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildMealBrief() {
    return Container(
      padding: EdgeInsets.all(Responsive.w(15)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(Responsive.w(20)),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.orangeAccent,
            child: Icon(Icons.fastfood, color: Colors.white, size: 20),
          ),
          SizedBox(width: Responsive.w(15)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.meal.title, 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  widget.meal.price == "0" ? "وجبة خيرية (مجانية)" : "السعر: ${widget.meal.price} ج.م", 
                  style: const TextStyle(color: Colors.white70, fontSize: 13)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContainer() {
    return Container(
      padding: EdgeInsets.all(Responsive.w(25)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(Responsive.w(30)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_ind_outlined, color: Color(0xff1b5e20), size: 22),
              const SizedBox(width: 8),
              Text(
                "بيانات الاستلام",
                style: TextStyle(fontSize: Responsive.sp(18), fontWeight: FontWeight.bold, color: const Color(0xff1b5e20)),
              ),
            ],
          ),
          SizedBox(height: Responsive.h(20)),
          _inputField(nameController, "اسم المسؤول عن الاستلام", Icons.person_outline),
          SizedBox(height: Responsive.h(15)),
          _inputField(phoneController, "رقم التواصل (موبايل)", Icons.phone_android_outlined, isPhone: true),
          SizedBox(height: Responsive.h(15)),
          _inputField(timeController, "موعد الاستلام المتوقع", Icons.access_time_rounded),
          SizedBox(height: Responsive.h(15)),
          _inputField(notesController, "ملاحظات إضافية", Icons.note_alt_outlined, maxLines: 2),
          SizedBox(height: Responsive.h(30)),
          _buildConfirmButton(_isProcessing),
        ],
      ),
    );
  }

  Widget _inputField(TextEditingController controller, String hint, IconData icon, {bool isPhone = false, int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      textAlign: TextAlign.right, // يدعم الواجهة العربية
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xff1b5e20), size: 20),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xff4caf50), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildConfirmButton(bool loading) {
    return SizedBox(
      width: double.infinity,
      height: Responsive.h(55),
      child: ElevatedButton(
        onPressed: loading ? null : () => confirm(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffffa000), // لون برتقالي لتمييز الزر التفاعلي
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[400],
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: loading 
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
          : Text(
              "تأكيد الحجز النهائي",
              style: TextStyle(fontSize: Responsive.sp(17), fontWeight: FontWeight.bold),
            ),
      ),
    );
  }
}