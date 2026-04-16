import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'provider/auth_provider.dart';
import 'provider/meal_provider.dart'; 
import 'screens/loginpage.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MealProvider()),
      ],
      child: const Etaam(),
    ),
  );
}

class Etaam extends StatelessWidget {
  const Etaam({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'إطعام',
      theme: ThemeData(
        fontFamily: 'Cairo',
        primarySwatch: Colors.green,
      ),

      home: StreamBuilder<fb.User?>(
        stream: fb.FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const LoginPage();
          }

          final user = snapshot.data!;

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get()
                .timeout(const Duration(seconds: 10), onTimeout: () {
                  throw Exception("Timeout");
                }),
            builder: (context, userSnap) {

              if (userSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (userSnap.hasError || !userSnap.hasData || !userSnap.data!.exists) {
                // بنعمل signOut عشان ننظف الجهاز من مستخدم ملوش بيانات
                fb.FirebaseAuth.instance.signOut();
                return const LoginPage();
              }

              final data = userSnap.data!.data() as Map<String, dynamic>;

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
      ),
    );
  }
}