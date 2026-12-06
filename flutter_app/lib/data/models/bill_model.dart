// Bill model.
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

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: (json['id'] as num).toInt(),
      appointmentId: (json['appointmentId'] as num).toInt(),
      billNo: json['billNo'] as String? ?? '',
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0.0,
      extraCharges: (json['extraCharges'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMode: json['paymentMode'] as String? ?? '',
      paymentStatus: json['paymentStatus'] as String? ?? '',
      createdAt: json['createdAt'] as String?,
      appointment: json['appointment'] as Map<String, dynamic>?,
    );
  }

  Color paymentStatusColor() {
    switch (paymentStatus) {
      case 'Paid':
        return const Color(0xFF2E7D32);
      case 'Pending':
        return const Color(0xFFF59E0B);
      case 'Cancelled':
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
  final String paymentMode; // Cash | Card | UPI | Insurance
  final String paymentStatus; // Paid | Pending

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
