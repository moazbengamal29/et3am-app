import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import 'home_page.dart';
import 'loginpage.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb.User?>(
      stream: fb.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        
        // ⏳ Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ❌ مش مسجل دخول
        if (!snapshot.hasData) {
          return const LoginPage();
        }

        // ✅ مسجل دخول → هجيب بياناته من Firestore
        final user = snapshot.data!;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, snap) {

            if (!snap.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data = snap.data!.data() as Map<String, dynamic>;

            // 🔥 تحديث Provider تلقائي
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<AuthProvider>().setUser(
                data['name'] ?? "مستخدم",
                data['userType'] ?? "user",
                data['email'] ?? "",
              );
            });

            return const HomePage();
          },
        );
      },
    );
  }
}