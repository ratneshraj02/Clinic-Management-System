import 'package:flutter/material.dart';

class BillModel {
  final int id;
  final int appointmentId;
  final String billNo;
  final double consultationFee;
  final double extraCharges;
  final double totalAmount;
  final String paymentMode;
  final String paymentStatus;
  final String? createdAt;
  final Map<String, dynamic>? appointment;

  BillModel({
    required this.id,
    required this.appointmentId,
    required this.billNo,
    required this.consultationFee,
    required this.extraCharges,
    required this.totalAmount,
    required this.paymentMode,
    required this.paymentStatus,
    this.createdAt,
    this.appointment,
  });

  // Safe integer parsing
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  // Safe double parsing
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: _toInt(json['id']),
      appointmentId: _toInt(json['appointmentId']),
      billNo: json['billNo']?.toString() ?? '',
      consultationFee: _toDouble(json['consultationFee']),
      extraCharges: _toDouble(json['extraCharges']),
      totalAmount: _toDouble(json['totalAmount']),
      paymentMode: json['paymentMode']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      createdAt: json['createdAt']?.toString(),
      appointment: json['appointment'] is Map
          ? Map<String, dynamic>.from(json['appointment'])
          : null,
    );
  }

  Color paymentStatusColor() {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
        return const Color(0xFF2E7D32);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'cancelled':
        return const Color(0xFFB3261E);
      default:
        return const Color(0xFF6B7A8D);
    }
  }
}

class GenerateBillRequest {
  final int appointmentId;
  final double consultationFee;
  final double extraCharges;
  final String paymentMode;
  final String paymentStatus;

  GenerateBillRequest({
    required this.appointmentId,
    required this.consultationFee,
    required this.extraCharges,
    required this.paymentMode,
    required this.paymentStatus,
  });

  Map<String, dynamic> toJson() {
    return {
      'appointmentId': appointmentId,
      'consultationFee': consultationFee,
      'extraCharges': extraCharges,
      'paymentMode': paymentMode,
      'paymentStatus': paymentStatus,
    };
  }
}
