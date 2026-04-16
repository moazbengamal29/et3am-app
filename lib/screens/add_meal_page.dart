import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../provider/meal_provider.dart';
import '../models/meal.dart';
import '../utils/responsive.dart';

class AddMealPage extends StatefulWidget {
  const AddMealPage({super.key});
  @override
  State<AddMealPage> createState() => _AddMealPageState();
}

class _AddMealPageState extends State<AddMealPage> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final hoursController = TextEditingController();

  String offerType = "donation";
  bool isDelivery = false;
  bool isPickup = true;
  bool isDonorDelivery = false;
  bool _isSubmitting = false;

  // ✅ الدالة المعدلة لربط الوجبة بالمستخدم (Publisher) باستخدام الحقول الصحيحة
  void _submitMeal(String userType) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final auth = context.read<AuthProvider>();
      final mealProvider = context.read<MealProvider>();
      
      // التحقق من أن المستخدم مسجل دخول
      if (auth.userId == null) {
        throw Exception("يجب تسجيل الدخول أولاً ليتم ربط الوجبة بحسابك");
      }

      // 1. حساب تاريخ الانتهاء بناءً على الساعات المدخلة
      int hours = int.tryParse(hoursController.text.trim()) ?? 24;
      DateTime expiryDateTime = DateTime.now().add(Duration(hours: hours));

      // 2. تجهيز خيارات التوصيل
      List<String> options = [];
      if (userType.toLowerCase() == "restaurant") {
        if (isPickup) options.add("pickup");
        if (isDelivery) options.add("delivery");
      } else {
        options.add(isDonorDelivery ? "delivery_by_owner" : "pickup_from_location");
      }

      // 3. إنشاء كائن الوجبة (تم حذف publisherId المسبب للخطأ)
      final newMeal = Meal(
        id: "", // سيتولد تلقائياً في البروفايدر
        title: titleController.text.trim(),
        description: descController.text.trim(),
        publisherEmail: auth.userEmail, 
        price: offerType == "donation" ? "0" : priceController.text.trim(), 
        type: offerType,
        deliveryOptions: options,
        paymentMethod: "cash", 
        userId: auth.userId!, // الحقل الأساسي المستخدم في الـ Stream
        createdAt: DateTime.now(),
        expiryDate: expiryDateTime,
        status: 'available',
        publisherName: auth.userName ?? "فاعل خير",
      );

      // 4. استدعاء الـ Provider لإضافة الوجبة
      await mealProvider.addMeal(newMeal);

      if (mounted) {
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تم نشر مساهمتك بنجاح! ستظهر الآن في سجل مساهماتك 🌟", 
              style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Color(0xff1b5e20),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("حدث خطأ أثناء النشر: $e", style: const TextStyle(fontFamily: 'Cairo')), 
            backgroundColor: Colors.red
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final authWatch = context.watch<AuthProvider>();
    
    if (authWatch.userEmail == null && !authWatch.isLoading) {
      return const Scaffold(body: Center(child: Text("يرجى تسجيل الدخول")));
    }

    final currentUserType = authWatch.userType ?? "user";
    double cardWidth = Responsive.screenWidth > 600 ? Responsive.w(280) : Responsive.w(330);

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
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(height: Responsive.h(15)),
                    _buildTopHeader(),
                    SizedBox(height: Responsive.h(15)),
                    SizedBox(width: cardWidth * 0.95, child: _buildSmartThankYouCard(currentUserType)),
                    SizedBox(height: Responsive.h(20)),
                    Container(
                      width: cardWidth,
                      padding: EdgeInsets.all(Responsive.w(20)),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.98),
                        borderRadius: BorderRadius.circular(Responsive.w(12)),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (currentUserType.toLowerCase() == "restaurant") ...[
                            _sectionHeader("نوع المساهمة", Icons.auto_awesome),
                            Row(children: [
                              _customChoiceChip("تبرع مجاني", "donation", Icons.favorite_rounded),
                              SizedBox(width: Responsive.w(10)),
                              _customChoiceChip("وجبة مخفضة", "discount", Icons.sell_rounded),
                            ]),
                            SizedBox(height: Responsive.h(15)),
                          ],

                          _sectionHeader("بيانات الوجبة", Icons.edit_note_rounded),
                          _premiumField(titleController, "اسم الوجبة (مثلاً: أرز ودجاج)", Icons.fastfood_rounded),
                          SizedBox(height: Responsive.h(10)),
                          _premiumField(descController, "وصف قصير للوجبة", Icons.description_rounded, maxLines: 2),
                          SizedBox(height: Responsive.h(15)),

                          if (offerType == "discount") ...[
                            _sectionHeader("تفاصيل السعر والصلاحية", Icons.monetization_on_rounded),
                            Row(children: [
                              Expanded(child: _premiumField(priceController, "السعر", Icons.payments_rounded, isNumber: true)),
                              SizedBox(width: Responsive.w(10)),
                              Expanded(child: _premiumField(hoursController, "ساعات الصلاحية", Icons.timer_rounded, isNumber: true)),
                            ]),
                          ] else ...[
                            _sectionHeader("مدة صلاحية الوجبة", Icons.timer_rounded),
                            _premiumField(hoursController, "كم ساعة تظل الوجبة صالحة؟", Icons.history_toggle_off_rounded, isNumber: true),
                          ],

                          SizedBox(height: Responsive.h(15)),
                          _sectionHeader("خيارات الاستلام", Icons.local_shipping_rounded),
                          _buildStyledDeliveryOptions(currentUserType),
                          SizedBox(height: Responsive.h(25)),

                          _buildSubmitButton(currentUserType, _isSubmitting),
                        ],
                      ),
                    ),
                    SizedBox(height: Responsive.h(30)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Widgets ---
  Widget _buildTopHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22),
          onPressed: () => Navigator.pop(context),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("إضافة وجبة جديدة", style: TextStyle(fontSize: Responsive.sp(20), color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
            Text("ساهم في تقليل هدر الطعام", style: TextStyle(fontSize: Responsive.sp(11), color: Colors.white.withOpacity(0.8), fontFamily: 'Cairo')),
          ],
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: Responsive.h(10)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff1b5e20), size: 18),
          SizedBox(width: Responsive.w(8)),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: const Color(0xff1b5e20), fontSize: Responsive.sp(14), fontFamily: 'Cairo')),
        ],
      ),
    );
  }

  Widget _premiumField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (v) => (v == null || v.isEmpty) ? "هذا الحقل مطلوب" : null,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xff1b5e20), size: 18),
        hintText: hint,
        hintStyle: TextStyle(fontSize: Responsive.sp(12), color: Colors.grey, fontFamily: 'Cairo'),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.all(Responsive.w(12)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xff4caf50), width: 1.5)),
      ),
    );
  }

  Widget _customChoiceChip(String label, String value, IconData icon) {
    bool isSelected = offerType == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => offerType = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xff1b5e20) : Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey[600]),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
          ]),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(String type, bool loading) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: loading ? null : () => _submitMeal(type),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffff8f00),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
        child: loading 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text("نشر الوجبة الآن", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
      ),
    );
  }

  Widget _buildSmartThankYouCard(String userType) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.volunteer_activism, color: Colors.orangeAccent),
        const SizedBox(width: 12),
        Expanded(child: Text(
          userType.toLowerCase() == "restaurant" ? "مساهمتك كـ مطعم تصنع فرقاً كبيراً!" : "شكراً لمبادرتك الطيبة في إطعام الطعام.", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontFamily: 'Cairo'),
        )),
      ]),
    );
  }

  Widget _buildStyledDeliveryOptions(String type) {
    bool isRest = type.toLowerCase() == "restaurant";
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(10)),
      child: isRest ? Column(children: [
        CheckboxListTile(activeColor: const Color(0xff1b5e20), title: const Text("استلام من الفرع", style: TextStyle(fontFamily: 'Cairo')), value: isPickup, onChanged: (v) => setState(() => isPickup = v!)),
        CheckboxListTile(activeColor: const Color(0xff1b5e20), title: const Text("خدمة توصيل", style: TextStyle(fontFamily: 'Cairo')), value: isDelivery, onChanged: (v) => setState(() => isDelivery = v!)),
      ]) : Column(children: [
        RadioListTile(activeColor: const Color(0xff1b5e20), title: const Text("الاستلام من موقعي", style: TextStyle(fontFamily: 'Cairo')), value: false, groupValue: isDonorDelivery, onChanged: (v) => setState(() => isDonorDelivery = v as bool)),
        RadioListTile(activeColor: const Color(0xff1b5e20), title: const Text("سأقوم بتوصيلها", style: TextStyle(fontFamily: 'Cairo')), value: true, groupValue: isDonorDelivery, onChanged: (v) => setState(() => isDonorDelivery = v as bool)),
      ]),
    );
  }
}