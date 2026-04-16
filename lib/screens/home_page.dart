import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import 'add_meal_page.dart';
import 'offers_page.dart';
import 'donations_page.dart';
import 'loginpage.dart';
import 'my_profile_page.dart';
import '../utils/responsive.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(25))),
          backgroundColor: Colors.white.withOpacity(0.95),
          title: Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.redAccent, size: Responsive.sp(24)),
              SizedBox(width: Responsive.w(10)),
              Text("تسجيل الخروج", style: TextStyle(fontSize: Responsive.sp(20), fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            "هل أنت متأكد أنك تريد مغادرة إطعام؟ نحن بانتظار عودتك دائماً.",
            style: TextStyle(fontSize: Responsive.sp(16), color: Colors.grey[800]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("بقاء", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: Responsive.sp(16))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(12))),
                elevation: 0,
              ),
              onPressed: () {
                context.read<AuthProvider>().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              child: Text("خروج", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16))),
            ),
          ],
        ),
      ),
    );
  }

  void _showNeedDialog(BuildContext context) {
    final TextEditingController needController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.w(25))),
          title: Text(
            "ماذا تحتاج الدار اليوم؟",
            style: TextStyle(color: const Color(0xff1b5e20), fontSize: Responsive.sp(20), fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "اكتب احتياجات النزلاء ليراها المتبرعون فوراً.",
                style: TextStyle(fontSize: Responsive.sp(14), color: Colors.grey[700]),
              ),
              SizedBox(height: Responsive.h(15)),
              TextField(
                controller: needController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "مثلاً: محتاجين وجبات لـ 30 طفل...",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("إلغاء", style: TextStyle(fontSize: Responsive.sp(16), color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff1b5e20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (needController.text.isNotEmpty) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("تم نشر طلبك بنجاح!"), backgroundColor: Colors.green),
                  );
                }
              },
              child: Text("نشر الآن", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16))),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    
    final auth = context.watch<AuthProvider>();
    // نوحد الحالة للمقارنة
    String userType = auth.userType?.trim().toLowerCase() ?? "user"; 
    String userName = auth.userName ?? "مستخدم";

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
          
          Positioned(
            top: Responsive.h(-50),
            right: Responsive.w(-50),
            child: CircleAvatar(
              radius: Responsive.w(120), 
              backgroundColor: Colors.white.withOpacity(0.05)
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                SizedBox(height: Responsive.h(20)),
                _buildHomeHeader(userType, userName, context),
                _buildActivityCardTransparent(context, userType),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.w(30)),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "ماذا تود أن تفعل اليوم؟",
                      style: TextStyle(color: Colors.white, fontSize: Responsive.sp(20), fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                
                SizedBox(height: Responsive.h(10)),
                
                Expanded(
                  child: GridView.count(
                    padding: EdgeInsets.fromLTRB(Responsive.w(25), Responsive.h(10), Responsive.w(25), Responsive.w(25)),
                    crossAxisCount: Responsive.screenWidth > 600 ? 3 : 2,
                    mainAxisSpacing: Responsive.w(20),
                    crossAxisSpacing: Responsive.w(20),
                    childAspectRatio: 0.85, 
                    children: _buildHomeMenu(context, userType),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeHeader(String userType, String userName, BuildContext context) {
    // ✅ الحل هنا: تحديد مسمى دقيق لكل حالة عشان "المستخدم العادي" مياخدش لقب "متبرع"
    String userTypeArabic = "";
    
    if (userType == "restaurant" || userType == "مطعم") {
      userTypeArabic = "مطعم شريك";
    } else if (userType == "charity" || userType == "جمعية") {
      userTypeArabic = "جهة خيرية";
    } else if (userType == "donor" || userType == "متبرع" || userType == "hotel" || userType == "hall") {
      userTypeArabic = "متبرع عام";
    } else {
      userTypeArabic = "مستخدم"; // للحساب العادي (user)
    }

    return Container(
      padding: EdgeInsets.all(Responsive.w(15)),
      margin: EdgeInsets.symmetric(horizontal: Responsive.w(20)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(Responsive.w(30)),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: Responsive.w(26),
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Icon(Icons.person_rounded, color: Colors.white, size: Responsive.sp(28)),
          ),
          SizedBox(width: Responsive.w(15)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("أهلاً بك، $userName", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(17), fontWeight: FontWeight.bold)),
                Text(userTypeArabic, style: TextStyle(color: Colors.white70, fontSize: Responsive.sp(12))),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.power_settings_new_rounded, color: Colors.redAccent[100], size: Responsive.sp(24)),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCardTransparent(BuildContext context, String userType) {
    bool isRestaurant = (userType == "restaurant" || userType == "مطعم");
    bool isCharity = (userType == "charity" || userType == "جمعية");

    String cardTitle = isRestaurant ? "إدارة المطعم" : isCharity ? "إدارة المؤسسة" : "نشاطي الشخصي";
    String sub1 = isRestaurant ? "الخصومات" : isCharity ? "الحجوزات" : "طلباتي";
    String sub2 = isRestaurant ? "المساهمات" : isCharity ? "الطلبات" : "تبرعاتي";

    return Container(
      margin: EdgeInsets.all(Responsive.w(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Responsive.w(30)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: InkWell(
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfilePage()));
              setState(() {}); 
            },
            child: Container(
              padding: EdgeInsets.all(Responsive.w(20)),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(Responsive.w(30)),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(Responsive.w(10)),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                    child: Icon(Icons.analytics_outlined, color: Colors.white, size: Responsive.sp(30)),
                  ),
                  SizedBox(width: Responsive.w(15)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cardTitle, style: TextStyle(color: Colors.white, fontSize: Responsive.sp(17), fontWeight: FontWeight.bold)),
                        SizedBox(height: Responsive.h(8)),
                        Row(
                          children: [
                            _miniBadge(sub1, Colors.amber),
                            SizedBox(width: Responsive.w(8)),
                            _miniBadge(sub2, Colors.lightGreenAccent),
                          ],
                        )
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: Responsive.sp(16)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniBadge(String label, Color dotColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Responsive.w(8), vertical: Responsive.h(4)),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6, color: dotColor),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
        ],
      ),
    );
  }

  List<Widget> _buildHomeMenu(BuildContext context, String userType) {
    List<Widget> menuItems = [];

    // خيارات المطعم
    if (userType == "restaurant" || userType == "مطعم") {
      menuItems.add(_premiumMenuCard(context, "إضافة وجبة", "شارك الفائض الآن", Icons.add_task_rounded, const Color(0xffffa000), () async {
        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMealPage()));
        if (res == true) setState(() {});
      }));
    }

    // خيارات الجمعيات
    if (userType == "charity" || userType == "جمعية") {
      menuItems.add(_premiumMenuCard(context, "طلبات التبرع", "إدارة التوزيع", Icons.volunteer_activism_rounded, const Color(0xff66bb6a), () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const DonationsPage())); 
      }));
      menuItems.add(_premiumMenuCard(context, "أضف احتياج", "اطلب ما تحتاجه الدار", Icons.campaign_rounded, const Color(0xffef5350), () {
        _showNeedDialog(context); 
      }));
    }

    // خيارات المتبرعين (بكل أنواعهم)
    if (userType == "donor" || userType == "hotel" || userType == "hall" || userType == "متبرع") {
      menuItems.add(_premiumMenuCard(context, "تبرع الآن", "أطعم مسكيناً", Icons.favorite_rounded, const Color(0xffef5350), () async {
        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMealPage()));
        if (res == true) setState(() {});
      }));
    }

    // خيار عام للكل (المستخدم العادي هيشوف ده بس)
    menuItems.add(_premiumMenuCard(context, "تصفح العروض", "وجبات بأسعار مخفضة", Icons.fastfood_rounded, const Color(0xffffca28), () async {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const OffersPage())); 
      setState(() {});
    }));

    return menuItems;
  }

  Widget _premiumMenuCard(BuildContext context, String title, String subtitle, IconData icon, Color accentColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Responsive.w(30)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(Responsive.w(30)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Responsive.w(12)),
              decoration: BoxDecoration(color: accentColor.withOpacity(0.12), shape: BoxShape.circle),
              child: Icon(icon, color: accentColor, size: Responsive.sp(36)),
            ),
            SizedBox(height: Responsive.h(10)),
            Text(title, style: TextStyle(fontSize: Responsive.sp(15), fontWeight: FontWeight.bold, color: const Color(0xff1b5e20))),
            Text(subtitle, style: TextStyle(fontSize: Responsive.sp(10), color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}