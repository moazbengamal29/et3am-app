import 'package:cloud_firestore/cloud_firestore.dart';

class Meal {
  String id;
  String title;
  String description;
  final String? publisherEmail; // الحقل اللي أضفناه
  String price; 
  String? oldPrice;
  String type;
  List<String> deliveryOptions;
  String paymentMethod;
  String userId;
  DateTime createdAt;
  DateTime expiryDate; 
  String status;
  
  String? reservedBy;       
  String? reservedByPhone;  
  String? pickupTime;       
  String? bookingNotes;     
  String publisherName; 

  Meal({
    required this.id,
    required this.title,
    required this.description,
    this.publisherEmail, // ✅ تم إضافة الحقل هنا في المشيد (Constructor)
    required this.price,
    this.oldPrice,
    required this.type,
    required this.deliveryOptions,
    required this.paymentMethod,
    required this.userId,
    required this.createdAt,
    required this.expiryDate, 
    this.status = "available",
    this.reservedBy,
    this.reservedByPhone,
    this.pickupTime,        
    this.bookingNotes,      
    this.publisherName = "فاعل خير", 
  });

  // ✅ دالة محسنة لعرض الوقت المتبقي
  String get remainingTimeText {
    final now = DateTime.now();
    final difference = expiryDate.difference(now);

    if (difference.isNegative || difference.inSeconds <= 0) {
      return "انتهت الصلاحية"; 
    } 
    
    if (difference.inDays > 0) {
      return "تنتهي خلال ${difference.inDays} يوم";
    } else if (difference.inHours > 0) {
      int hours = difference.inHours;
      int minutes = difference.inMinutes % 60;
      return "باقي $hours ساعة و $minutes دقيقة";
    } else if (difference.inMinutes > 0) {
      return "تنتهي خلال ${difference.inMinutes} دقيقة";
    } else {
      return "تنتهي الآن";
    }
  }

  // ✅ تحويل البيانات لـ Map لرفعها لـ Firestore
  Map<String, dynamic> toMap() {
    return {
      "mealId": id,
      "title": title,
      "description": description,
      "publisherEmail": publisherEmail, // ✅ لازم يتضاف هنا عشان يترفع للسيرفر
      "price": price,
      "oldPrice": oldPrice,
      "type": type,
      "deliveryOptions": deliveryOptions,
      "paymentMethod": paymentMethod,
      "userId": userId,
      "createdAt": Timestamp.fromDate(createdAt),
      "expiryDate": Timestamp.fromDate(expiryDate), 
      "status": status,
      "reservedBy": reservedBy,
      "reservedByPhone": reservedByPhone,
      "pickupTime": pickupTime,     
      "bookingNotes": bookingNotes, 
      "publisherName": publisherName,
    };
  }

  // ✅ Factory لاستقبال البيانات من Firestore
  factory Meal.fromMap(Map<String, dynamic> map, String docId) {
    
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      if (date is Timestamp) return date.toDate(); 
      if (date is String) return DateTime.tryParse(date) ?? DateTime.now(); 
      return DateTime.now();
    }

    return Meal(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: map['price']?.toString() ?? '0',
      oldPrice: map['oldPrice']?.toString(),
      type: map['type'] ?? '',
      deliveryOptions: List<String>.from(map['deliveryOptions'] ?? []),
      paymentMethod: map['paymentMethod'] ?? '',
      userId: map['userId'] ?? map['publisherId'] ?? '', 
      publisherEmail: map['publisherEmail'], // ✅ تم الربط هنا
      createdAt: parseDate(map['createdAt']), 
      expiryDate: parseDate(map['expiryDate']),
      status: map['status'] ?? 'available',
      reservedBy: map['reservedBy'],
      reservedByPhone: map['reservedByPhone'],
      pickupTime: map['pickupTime'],      
      bookingNotes: map['bookingNotes'],  
      publisherName: map['publisherName'] ?? 'فاعل خير',
    );
  }
}