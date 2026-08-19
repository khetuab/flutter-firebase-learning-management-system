import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String id;
  final String userId;
  final String courseId;
  final double amount;
  final String paymentMethod; // e.g. 'credit_card', 'paypal'
  final DateTime paymentDate;
  final String status; // 'completed', 'pending', 'failed'

  Payment({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.amount,
    required this.paymentMethod,
    required this.paymentDate,
    required this.status,
  });

  factory Payment.fromMap(String id, Map<String, dynamic> data) => Payment(
    id: id,
    userId: data['userId'],
    courseId: data['courseId'],
    amount: data['amount'].toDouble(),
    paymentMethod: data['paymentMethod'],
    paymentDate: (data['paymentDate'] as Timestamp).toDate(),
    status: data['status'],
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'courseId': courseId,
    'amount': amount,
    'paymentMethod': paymentMethod,
    'paymentDate': paymentDate,
    'status': status,
  };
}