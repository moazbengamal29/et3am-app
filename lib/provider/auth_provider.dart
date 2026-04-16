import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal.dart'; 

class AuthProvider extends ChangeNotifier {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _userName;
  String? _userType;
  String? _userEmail;
  
  bool _isLoading = false;
  String? _errorMessage;

  final List<Meal> _myContributions = [];

  // ✅ Getters
  String? get userName => _userName;
  String? get userType => _userType;
  String? get userEmail => _userEmail;
  
  // حل مشكلة الخطأ: نستخدم الـ UID من فيسبوك كـ معرف فريد للمستخدم
  String? get userId => _auth.currentUser?.uid; 

  List<Meal> get myContributions => _myContributions;
  bool get isLoading => _isLoading; 
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _auth.currentUser != null;

  // ---------------------------------------------------------
  // ✅ دالة تسجيل الدخول بواسطة جوجل
  // ---------------------------------------------------------
  Future<UserCredential?> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      _userEmail = userCredential.user?.email;
      _userName = userCredential.user?.displayName;
      
      _isLoading = false;
      notifyListeners();
      return userCredential;
    } catch (e) {
      _errorMessage = "حدث خطأ أثناء تسجيل الدخول بجوجل";
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ---------------------------------------------------------
  // ✅ دالة تسجيل الدخول التقليدية
  // ---------------------------------------------------------
  Future<bool> loginUser(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      _userEmail = userCredential.user?.email;
      _userName = userCredential.user?.displayName;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = "بيانات الدخول غير صحيحة";
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ دالة تحديث بيانات المستخدم في الذاكرة
  void setUser(String name, String type, String email) {
    _userName = name;
    _userType = type;
    _userEmail = email;
    notifyListeners(); 
  }

  void addContribution(Meal meal) {
    _myContributions.insert(0, meal);
    notifyListeners(); 
  }

  // ---------------------------------------------------------
  // ✅ دالة حجز الوجبة في الفايربيس (تحديث حقيقي)
  // ---------------------------------------------------------
  Future<bool> reserveMeal(
    Meal meal, 
    String charityName, 
    String phone, {
    String pickupTime = "", 
    String notes = ""
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. تحديث المستند في كوليكشن الوجبات بفايربيس
      await _firestore.collection('meals').doc(meal.id).update({
        'status': 'reserved',
        'reservedBy': charityName,
        'reservedByPhone': phone,
        'pickupTime': pickupTime,
        'bookingNotes': notes,
        'reservedAt': FieldValue.serverTimestamp(), 
      });

      // 2. تحديث القائمة المحلية
      int index = _myContributions.indexWhere((m) => m.id == meal.id);
      if (index != -1) {
        _myContributions[index].status = "reserved";
        _myContributions[index].reservedBy = charityName;
        _myContributions[index].reservedByPhone = phone;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print("Error reserving meal: $e");
      _errorMessage = "فشل تحديث الحجز في السيرفر";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ دالة تسجيل الخروج الكامل
  void logout() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      print("Error during logout: $e");
    }
    
    _userName = null;
    _userType = null;
    _userEmail = null;
    _errorMessage = null;
    _myContributions.clear(); 
    notifyListeners();
  }
}