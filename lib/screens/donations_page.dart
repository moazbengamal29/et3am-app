import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/responsive.dart'; 
import '../models/meal.dart';
import 'confirm_reservation.dart'; 

class DonationsPage extends StatefulWidget {
  const DonationsPage({super.key});

  @override
  State<DonationsPage> createState() => _DonationsPageState();
}

class _DonationsPageState extends State<DonationsPage> {
  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    // ✅ الاستعلام: يجلب فقط المتاح (available) وبسعر 0 (تبرعات)
    // مرتبة من الأحدث إلى الأقدم
    final Query donationQuery = FirebaseFirestore.instance
        .collection('meals')
        .where('status', isEqualTo: "available")
        .where('price', isEqualTo: "0")
        .orderBy('createdAt', descending: true);

    return Scaffold(
      body: Stack(
        children: [
          // الخلفية المتدرجة الموحدة للهوية البصرية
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
                _buildModernHeader(context),
                SizedBox(height: Responsive.h(25)),
                
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: donationQuery.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      }
                      
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text("حدث خطأ في جلب البيانات", 
                            style: TextStyle(color: Colors.white)
                          )
                        );
                      }

                      final now = DateTime.now();
                      final allDocs = snapshot.data?.docs ?? [];
                      
                      // فلترة الوجبات المنتهية صلاحيتها برمجياً (expiryDate)
                      final activeMeals = allDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final expiry = (data['expiryDate'] as Timestamp?)?.toDate() ?? now;
                        return expiry.isAfter(now);
                      }).toList();

                      if (activeMeals.isEmpty) {
                        return _buildEmptyDonations();
                      }

                      return ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
                        itemCount: activeMeals.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, i) {
                          var data = activeMeals[i].data() as Map<String, dynamic>;
                          // تحويل البيانات إلى Object Meal لسهولة التعامل مع الخصائص
                          Meal meal = Meal.fromMap(data, activeMeals[i].id);
                          return _DonationCard(meal: meal);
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

  Widget _buildModernHeader(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
      padding: EdgeInsets.symmetric(vertical: Responsive.h(12), horizontal: Responsive.w(10)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(Responsive.w(25)),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: Responsive.sp(22)),
            onPressed: () => Navigator.pop(context),
          ),
          Text("الوجبات الخيرية", 
            style: TextStyle(
              fontSize: Responsive.sp(22), 
              fontWeight: FontWeight.bold, 
              color: Colors.white
            )
          ),
          const SizedBox(width: 48), 
        ],
      ),
    );
  }

  Widget _buildEmptyDonations() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.volunteer_activism_outlined, color: Colors.white54, size: Responsive.sp(60)),
          SizedBox(height: Responsive.h(10)),
          const Text("لا توجد تبرعات متاحة حالياً", 
            style: TextStyle(color: Colors.white70, fontSize: 16)
          ),
        ],
      ),
    );
  }
}

class _DonationCard extends StatelessWidget {
  final Meal meal;
  const _DonationCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => ConfirmReservationPage(meal: meal))
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: Responsive.h(20)),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.96),
          borderRadius: BorderRadius.circular(Responsive.w(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08), 
              blurRadius: Responsive.w(15), 
              offset: Offset(0, Responsive.h(8))
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Responsive.w(30)),
          child: Stack(
            children: [
              // شريط جانبي أخضر ليرمز للعمل الخيري
              Positioned(
                right: 0, top: 0, bottom: 0,
                child: Container(width: Responsive.w(6), color: const Color(0xff4caf50)),
              ),
              Padding(
                padding: EdgeInsets.all(Responsive.w(20)),
                child: Row(
                  children: [
                    // أيقونة القلب (التبرع)
                    Container(
                      padding: EdgeInsets.all(Responsive.w(12)),
                      decoration: BoxDecoration(
                        color: const Color(0xff4caf50).withOpacity(0.1), 
                        shape: BoxShape.circle
                      ),
                      child: Icon(Icons.favorite_rounded, 
                        color: const Color(0xff4caf50), 
                        size: Responsive.sp(30)
                      ),
                    ),
                    SizedBox(width: Responsive.w(20)),
                    
                    // بيانات الوجبة
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(meal.title, 
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18), 
                                    fontWeight: FontWeight.bold, 
                                    color: const Color(0xff1b5e20)
                                  ), 
                                  overflow: TextOverflow.ellipsis
                                ),
                              ),
                              _buildTimerBadge(meal.remainingTimeText),
                            ],
                          ),
                          SizedBox(height: Responsive.h(5)),
                          Text(meal.description, 
                            style: TextStyle(
                              fontSize: Responsive.sp(13), 
                              color: Colors.grey[700]
                            ), 
                            maxLines: 2, 
                            overflow: TextOverflow.ellipsis
                          ),
                          SizedBox(height: Responsive.h(8)),
                          Row(
                            children: [
                              Icon(Icons.person_outline, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text("بواسطة: ${meal.publisherName}", 
                                style: TextStyle(
                                  fontSize: Responsive.sp(11), 
                                  color: Colors.grey[600]
                                )
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerBadge(String text) {
    bool isExpired = text == "انتهت الصلاحية";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isExpired ? Colors.red.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, 
            size: 12, 
            color: isExpired ? Colors.red : Colors.orange[800]
          ),
          const SizedBox(width: 4),
          Text(text, 
            style: TextStyle(
              fontSize: Responsive.sp(10), 
              color: isExpired ? Colors.red : Colors.orange[900], 
              fontWeight: FontWeight.bold
            )
          ),
        ],
      ),
    );
  }
}