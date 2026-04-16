import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/responsive.dart'; 
import '../models/meal.dart';
import 'confirm_reservation.dart'; 

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  // تتبع العروض المحفوظة محلياً (يمكن تطويرها لاحقاً لترتبط بـ Firestore)
  Set<String> savedOffers = {};

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    // ✅ الاستعلام: يجلب الوجبات المتاحة (available) والتي سعرها لا يساوي "0" (عروض فقط)
    // ملاحظة: تأكد من عمل Index في Firebase إذا طلب منك ذلك في الـ Debug Console
    final Query query = FirebaseFirestore.instance
        .collection('meals')
        .where('status', isEqualTo: "available")
        .where('price', isNotEqualTo: "0") 
        .orderBy('price') 
        .orderBy('createdAt', descending: true);

    return Scaffold(
      body: Stack(
        children: [
          // الخلفية المتدرجة الثابتة للهوية البصرية للتطبيق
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
                _buildHeader(context),
                SizedBox(height: Responsive.h(15)),
                
                // عنوان القسم
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
                  child: Row(
                    children: [
                      const Icon(Icons.local_offer, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text("أحدث عروض الخصم", 
                        style: TextStyle(
                          color: Colors.white, 
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.sp(14)
                        )
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.h(10)),

                // قائمة العروض باستخدام StreamBuilder للتحديث اللحظي
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: query.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }
                      if (snapshot.hasError) {
                        return const Center(child: Text("حدث خطأ في تحميل البيانات", style: TextStyle(color: Colors.white)));
                      }

                      final now = DateTime.now();
                      final docs = snapshot.data?.docs ?? [];
                      
                      // فلترة العروض التي انتهى تاريخ صلاحيتها (expiryDate)
                      final activeOffers = docs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        // استخدام الموديل لتحويل البيانات وفحص الوقت
                        DateTime expiry = (data['expiryDate'] is Timestamp) 
                            ? (data['expiryDate'] as Timestamp).toDate() 
                            : DateTime.now();
                        return expiry.isAfter(now);
                      }).toList();

                      if (activeOffers.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: Responsive.w(20), vertical: Responsive.h(10)),
                        itemCount: activeOffers.length,
                        itemBuilder: (context, i) {
                          var data = activeOffers[i].data() as Map<String, dynamic>;
                          // تحويل الـ Map إلى Object من نوع Meal باستخدام الـ Factory اللي أنت عملته
                          Meal meal = Meal.fromMap(data, activeOffers[i].id);
                          
                          return _OfferCard(
                            meal: meal,
                            isSaved: savedOffers.contains(meal.id),
                            onSaveToggle: () => setState(() {
                              savedOffers.contains(meal.id) 
                                  ? savedOffers.remove(meal.id) 
                                  : savedOffers.add(meal.id);
                            }),
                          );
                        },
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
      padding: EdgeInsets.all(Responsive.w(8)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(Responsive.w(25)),
        border: Border.all(color: Colors.white.withOpacity(0.24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Text("تصفح العروض", 
            style: TextStyle(
              fontSize: Responsive.sp(19), 
              fontWeight: FontWeight.bold, 
              color: Colors.white
            )
          ),
          const SizedBox(width: 48), // لموازنة الأيقونة في الجهة المقابلة
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_basket_outlined, color: Colors.white54, size: 60),
          const SizedBox(height: 10),
          Text("لا توجد عروض متاحة حالياً", 
            style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(14))
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final Meal meal;
  final bool isSaved;
  final VoidCallback onSaveToggle;

  const _OfferCard({required this.meal, required this.isSaved, required this.onSaveToggle});

  @override
  Widget build(BuildContext context) {
    // حساب نسبة الخصم ديناميكياً
    String discountPercent = "";
    if (meal.oldPrice != null && meal.oldPrice != "0") {
      double oldP = double.tryParse(meal.oldPrice!) ?? 0;
      double newP = double.tryParse(meal.price) ?? 0;
      if (oldP > newP && oldP > 0) {
        discountPercent = "-${(((oldP - newP) / oldP) * 100).toInt()}%";
      }
    }

    return Container(
      margin: EdgeInsets.only(bottom: Responsive.h(18)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(Responsive.w(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08), 
            blurRadius: 12, 
            offset: const Offset(0, 6)
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Responsive.w(25)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // الشريط البرتقالي الجانبي لتمييز العروض
              Container(width: Responsive.w(6), color: Colors.orangeAccent),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => ConfirmReservationPage(meal: meal))
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(Responsive.w(15)),
                    child: Row(
                      children: [
                        // أيقونة الوجبة ونسبة الخصم
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(Responsive.w(12)),
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent.withOpacity(0.1), 
                                shape: BoxShape.circle
                              ),
                              child: Icon(Icons.restaurant_menu_rounded, 
                                color: Colors.orangeAccent, 
                                size: Responsive.sp(22)
                              ),
                            ),
                            if (discountPercent.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent, 
                                  borderRadius: BorderRadius.circular(8)
                                ),
                                child: Text(discountPercent, 
                                  style: const TextStyle(
                                    color: Colors.white, 
                                    fontSize: 10, 
                                    fontWeight: FontWeight.bold
                                  )
                                ),
                              )
                            ]
                          ],
                        ),
                        SizedBox(width: Responsive.w(15)),
                        
                        // تفاصيل الوجبة
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(meal.title, 
                                style: TextStyle(
                                  fontWeight: FontWeight.bold, 
                                  fontSize: Responsive.sp(15), 
                                  color: Colors.black87
                                ), 
                                overflow: TextOverflow.ellipsis
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.access_time, size: 12, color: Colors.orange[700]),
                                  const SizedBox(width: 4),
                                  // استخدام الدالة اللي أنت عملتها في الموديل للوقت المتبقي
                                  Text(meal.remainingTimeText, 
                                    style: TextStyle(
                                      color: Colors.orange[800], 
                                      fontSize: Responsive.sp(10), 
                                      fontWeight: FontWeight.bold
                                    )
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text("${meal.price} ج.م", 
                                    style: const TextStyle(
                                      color: Color(0xff1b5e20), 
                                      fontWeight: FontWeight.bold, 
                                      fontSize: 16
                                    )
                                  ),
                                  if (meal.oldPrice != null && meal.oldPrice != "0") ...[
                                    const SizedBox(width: 8),
                                    Text("${meal.oldPrice} ج.م", 
                                      style: TextStyle(
                                        color: Colors.grey.withOpacity(0.6), 
                                        fontSize: 11, 
                                        decoration: TextDecoration.lineThrough
                                      )
                                    ),
                                  ]
                                ],
                              ),
                              Text("بواسطة: ${meal.publisherName}", 
                                style: TextStyle(
                                  color: Colors.grey[600], 
                                  fontSize: Responsive.sp(10)
                                )
                              ),
                            ],
                          ),
                        ),
                        
                        // زر الحفظ (Bookmark)
                        IconButton(
                          icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border, 
                            color: Colors.orangeAccent, 
                            size: Responsive.sp(24)
                          ),
                          onPressed: onSaveToggle,
                        ),
                      ],
                    ),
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