import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal.dart';

class MealProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ إضافة وجبة إلى Firestore (مع ضمان وجود ID موحد)
  Future<void> addMeal(Meal meal) async {
    try {
      final collectionRef = _firestore.collection('meals');

      // توليد وثيقة جديدة للحصول على ID تلقائي
      DocumentReference docRef = collectionRef.doc();

      // تحديث الـ ID داخل الموديل قبل الرفع
      meal.id = docRef.id;

      // رفع البيانات باستخدام set لضمان تطابق الـ ID في الوثيقة مع الحقل داخلها
      await docRef.set(meal.toMap());

      debugPrint("✅ Meal added successfully with ID: ${docRef.id}");
    } catch (e) {
      debugPrint("❌ Error adding meal: $e");
      rethrow;
    }
  }

  // ✅ تحديث حالة الوجبة (حجز) في Firestore
  Future<void> reserveMeal({
    required String mealId, 
    required String name, 
    required String phone, 
    String? notes, 
    String? time
  }) async {
    try {
      if (mealId.isEmpty) throw Exception("Meal ID cannot be empty");

      await _firestore.collection('meals').doc(mealId).update({
        "status": "reserved",
        "reservedBy": name,
        "reservedByPhone": phone,
        "bookingNotes": notes,
        "pickupTime": time,
        "updatedAt": FieldValue.serverTimestamp(),
      });
      debugPrint("✅ Meal reserved successfully");
    } catch (e) {
      debugPrint("❌ Error reserving meal: $e");
      rethrow;
    }
  }

  // ✅ حذف الوجبة نهائياً
  Future<void> removeMeal(String mealId) async {
    try {
      if (mealId.isEmpty) return;
      await _firestore.collection('meals').doc(mealId).delete();
      debugPrint("✅ Meal deleted successfully");
    } catch (e) {
      debugPrint("❌ Error deleting meal: $e");
    }
  }

  // 🔥 الوجبات المتاحة للجميع (تظهر في الشاشة الرئيسية)
  Stream<List<Meal>> get allMealsStream {
    return _firestore
        .collection('meals')
        .where('status', isEqualTo: 'available') 
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Meal.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // ✅ التبرعات المتاحة فقط
  Stream<List<Meal>> get donationsStream {
    return _firestore
        .collection('meals')
        .where('type', isEqualTo: 'donation')
        .where('status', isEqualTo: 'available')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Meal.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ✅ العروض المتاحة فقط
  Stream<List<Meal>> get offersStream {
    return _firestore
        .collection('meals')
        .where('type', isEqualTo: 'discount')
        .where('status', isEqualTo: 'available')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Meal.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ✅ ستريم سجل المساهمات (يعرض المتاح والمحجوز للمستخدم الحالي)
  // ✅ ستريم سجل المساهمات (بدون orderBy لتجنب مشكلة الاختفاء)
  Stream<List<Meal>> myContributionsStream(String userId) {
    return _firestore
        .collection('meals')
        .where('userId', isEqualTo: userId) 
        .snapshots() // شلنا سطر الترتيب عشان الـ Index
        .map((snapshot) => snapshot.docs
            .map((doc) => Meal.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }
}