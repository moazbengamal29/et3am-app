import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../utils/responsive.dart';
import 'contributions_page.dart';
import 'loginpage.dart';

class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  // ✅ نافذة تعديل البيانات بتعديلات الـ Colors الجديدة
  void _showEditSheet(BuildContext context, String title, String label, bool isPassword) {
    final TextEditingController controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 25,
          right: 25,
          top: 25,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, 
                height: 4, 
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3), // التعديل الجديد
                  borderRadius: BorderRadius.circular(10)
                )
              ),
              SizedBox(height: Responsive.h(20)),
              Text(title, style: TextStyle(fontSize: Responsive.sp(19), fontWeight: FontWeight.bold, color: const Color(0xff1b5e20))),
              SizedBox(height: Responsive.h(25)),
              TextField(
                controller: controller,
                obscureText: isPassword,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  labelText: label,
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.05), // التعديل الجديد
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                  prefixIcon: Icon(isPassword ? Icons.lock_outline : Icons.person_outline, color: const Color(0xff1b5e20)),
                ),
              ),
              SizedBox(height: Responsive.h(25)),
              SizedBox(
                width: double.infinity,
                height: Responsive.h(55),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1b5e20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("تم تحديث بياناتك بنجاح ✨", textAlign: TextAlign.right),
                        backgroundColor: Colors.green[700],
                        behavior: SnackBarBehavior.floating,
                      )
                    );
                  },
                  child: Text("حفظ التغييرات", style: TextStyle(color: Colors.white, fontSize: Responsive.sp(16), fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    String userName = auth.userName ?? "مستخدم إطعام"; 
    String userEmail = auth.userEmail ?? "user@et3am.com";
    String userType = auth.userType?.toLowerCase() ?? "user";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("ملفي الشخصي", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xff1b5e20),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(userName, userEmail),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: Responsive.w(20), vertical: Responsive.h(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("إعدادات الحساب"),
                  _buildProfileTile(Icons.edit_note_rounded, "تغيير اسم المستخدم", () => _showEditSheet(context, "تعديل الاسم", "الاسم الجديد", false)),
                  _buildProfileTile(Icons.vpn_key_outlined, "تغيير كلمة المرور", () => _showEditSheet(context, "أمان الحساب", "كلمة المرور الجديدة", true)),
                  
                  SizedBox(height: Responsive.h(15)),
                  _sectionTitle("النشاط والسجلات"),
                  
                  if (["restaurant", "hotel", "hall"].contains(userType)) ...[
                    _buildProfileTile(Icons.history_edu_rounded, "سجل المساهمات السابقة", () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ContributionsPage()));
                    }),
                    _buildProfileTile(Icons.stars_rounded, "تقييمات الجهات الخيرية لك", () {}),
                  ] 
                  else if (userType == "charity") ...[
                    _buildProfileTile(Icons.assignment_turned_in_outlined, "سجل الاستلامات", () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ContributionsPage()));
                    }),
                    _buildProfileTile(Icons.notification_important_outlined, "طلبات الاحتياج الحالية", () {}),
                  ] 
                  else ...[
                    _buildProfileTile(Icons.favorite_outline_rounded, "سجل تبرعاتي", () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ContributionsPage()));
                    }),
                    _buildProfileTile(Icons.shopping_bag_outlined, "مشتريات وجبات التوفير", () {}),
                  ],

                  SizedBox(height: Responsive.h(40)),
                  _buildLogoutButton(context, auth),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name, String email) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: Responsive.h(40)),
      decoration: const BoxDecoration(
        color: Color(0xff1b5e20),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(50), bottomRight: Radius.circular(50)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 3), // التعديل الجديد
                ),
                child: CircleAvatar(
                  radius: Responsive.w(50),
                  backgroundColor: Colors.white.withValues(alpha: 0.1), // التعديل الجديد
                  child: Icon(Icons.person_rounded, size: Responsive.sp(55), color: Colors.white),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.amber,
                  child: Icon(Icons.camera_alt_rounded, size: 18, color: Colors.black87),
                ),
              ),
            ],
          ),
          SizedBox(height: Responsive.h(15)),
          Text(name, style: TextStyle(color: Colors.white, fontSize: Responsive.sp(22), fontWeight: FontWeight.bold)),
          Text(email, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: Responsive.sp(14), letterSpacing: 0.5)),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider auth) {
    return Center(
      child: InkWell(
        onTap: () {
          auth.logout();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: Responsive.w(30), vertical: Responsive.h(12)),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)), // التعديل الجديد
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
              const SizedBox(width: 10),
              Text("تسجيل الخروج", style: TextStyle(color: Colors.redAccent, fontSize: Responsive.sp(15), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 5, bottom: 12),
      child: Text(title, style: TextStyle(fontSize: Responsive.sp(17), fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildProfileTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))], // التعديل الجديد
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)), // التعديل الجديد
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xff1b5e20).withValues(alpha: 0.08), // التعديل الجديد
            shape: BoxShape.circle
          ),
          child: Icon(icon, color: const Color(0xff1b5e20), size: 22),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.sp(14), color: Colors.grey[800])),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}