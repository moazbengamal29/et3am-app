import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../provider/meal_provider.dart';
import '../models/meal.dart';
import '../utils/responsive.dart';

class ContributionsPage extends StatelessWidget {
  const ContributionsPage({super.key});

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("تسجيل الخروج", textAlign: TextAlign.right, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
        content: const Text("هل أنت متأكد أنك تريد الخروج من التطبيق؟", textAlign: TextAlign.right, style: TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء", style: TextStyle(color: Colors.grey, fontFamily: 'Cairo')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.of(context).pop(); 
            },
            child: const Text("خروج", style: TextStyle(color: Colors.red, fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  // عرض تفاصيل الحجز للمطعم/المتبرع عند الضغط على الكارت
  void _showReservationDetails(BuildContext context, Meal meal) {
    if (meal.status != 'reserved') return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: EdgeInsets.all(Responsive.w(25)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            SizedBox(height: Responsive.h(20)),
            Text("تفاصيل الحجز الوارد", style: TextStyle(fontSize: Responsive.sp(18), fontWeight: FontWeight.bold, color: Colors.green[800], fontFamily: 'Cairo')),
            const Divider(),
            _detailRow("الجهة الحاجزة", meal.reservedBy ?? "غير معروف", Icons.person),
            _detailRow("رقم التواصل", meal.reservedByPhone ?? "لا يوجد", Icons.phone),
            _detailRow("موعد الاستلام", meal.pickupTime ?? "غير محدد", Icons.access_time),
            if (meal.bookingNotes != null && meal.bookingNotes!.isNotEmpty)
              _detailRow("ملاحظات", meal.bookingNotes!, Icons.note),
            SizedBox(height: Responsive.h(20)),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff1b5e20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text("إغلاق", style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
          const SizedBox(width: 10),
          Text(":$label", style: TextStyle(color: Colors.grey[600], fontFamily: 'Cairo')),
          const SizedBox(width: 10),
          Icon(icon, size: 18, color: Colors.orangeAccent),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();
    
    if (authProvider.userId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("سجل المساهمات", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: Responsive.sp(20), color: Colors.white, fontFamily: 'Cairo')),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
            onPressed: () => _handleLogout(context),
          ),
          SizedBox(width: Responsive.w(10)),
        ],
      ),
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
            child: Column(
              children: [
                SizedBox(height: Responsive.h(10)),
                
                Expanded(
                  child: StreamBuilder<List<Meal>>(
                    // الربط باستخدام userId لضمان ظهور كل الوجبات (المحجوزة والمتاحة)
                    stream: mealProvider.myContributionsStream(authProvider.userId!),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return _buildEmptyState();
                      }

                      final contributions = snapshot.data!;

                      return Column(
                        children: [
                          _buildStatsHeader(contributions.length),
                          SizedBox(height: Responsive.h(20)),
                          Expanded(
                            child: ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: Responsive.w(15)),
                              itemCount: contributions.length,
                              physics: const BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                final meal = contributions[index];
                                return GestureDetector(
                                  onTap: () => _showReservationDetails(context, meal),
                                  child: _buildContributionCard(meal),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(int count) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
      padding: EdgeInsets.all(Responsive.w(15)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(Responsive.w(15)),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statTile(count.toString(), "وجبة مقدمة", Icons.auto_awesome),
          Container(width: 1, height: 35, color: Colors.white24),
          _statTile("نشط", "حالة الحساب", Icons.verified_user_rounded),
        ],
      ),
    );
  }

  Widget _statTile(String value, String label, IconData icon) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.orangeAccent, size: 16),
            const SizedBox(width: 5),
            Text(value, style: TextStyle(color: Colors.white, fontSize: Responsive.sp(18), fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
          ],
        ),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(11), fontFamily: 'Cairo')),
      ],
    );
  }

  Widget _buildContributionCard(Meal meal) {
    bool isDonation = meal.price == "0" || meal.type == 'donation';
    bool isReserved = meal.status == 'reserved';

    return Container(
      margin: EdgeInsets.only(bottom: Responsive.h(12)),
      padding: EdgeInsets.all(Responsive.w(12)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.98),
        borderRadius: BorderRadius.circular(Responsive.w(15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Responsive.w(10)),
            decoration: BoxDecoration(
              color: (isDonation ? Colors.green : Colors.orange).withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.w(12)),
            ),
            child: Icon(
              isDonation ? Icons.volunteer_activism_rounded : Icons.sell_rounded,
              color: isDonation ? Colors.green[700] : Colors.orange[800],
              size: 24,
            ),
          ),
          SizedBox(width: Responsive.w(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: Responsive.sp(14), color: Colors.black87, fontFamily: 'Cairo')),
                SizedBox(height: Responsive.h(4)),
                Row(
                  children: [
                    _badge(isReserved ? 'تم الحجز' : 'متاحة الآن', isReserved ? Colors.orange[800]! : Colors.blue[700]!),
                    const SizedBox(width: 8),
                    Text(isDonation ? "تبرع" : "${meal.price} ج.م", 
                      style: TextStyle(color: Colors.grey[600], fontSize: Responsive.sp(10), fontFamily: 'Cairo')),
                  ],
                ),
                if (isReserved)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_outlined, size: 12, color: Colors.green[700]),
                        const SizedBox(width: 4),
                        Text("اضغط لمعرفة من حجز الوجبة", style: TextStyle(color: Colors.green[700], fontSize: Responsive.sp(9), fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (isReserved)
            const Icon(Icons.info_outline, color: Colors.orangeAccent, size: 24)
          else
            const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: color, fontSize: Responsive.sp(9), fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2_outlined, color: Colors.white24, size: 60),
          const SizedBox(height: 10),
          Text("لا يوجد مساهمات مسجلة\nابدأ بنشر أول وجبة الآن!", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(14), fontFamily: 'Cairo')),
        ],
      ),
    );
  }
}