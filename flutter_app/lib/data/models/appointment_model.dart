// Appointment (queue) item.
import 'package:flutter/material.dart';

class AppointmentModel {
  final int id;
  final int patientId;
  final int doctorId;
  final String apptDate;
  final int tokenNo;
  final String status;
  final String? patientCode;
  final String? patientFullName;
  final int? patientAge;
  final String? patientGender;
  final String? patientPhone;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.apptDate,
    required this.tokenNo,
    required this.status,
    this.patientCode,
    this.patientFullName,
    this.patientAge,
    this.patientGender,
    this.patientPhone,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: _toInt(json['id']),
      patientId: _toInt(json['patientId']),
      doctorId: _toInt(json['doctorId']),
      apptDate: json['apptDate'] as String? ?? '',
      tokenNo: _toInt(json['tokenNo']),
      status: json['status'] as String? ?? 'Waiting',
      patientCode: json['patientCode'] as String?,
      patientFullName: json['patientFullName'] as String?,
      patientAge: _toInt(json['patientAge']),
      patientGender: json['patientGender'] as String?,
      patientPhone: json['patientPhone'] as String?,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  bool get isWaiting => status == 'Waiting';
  bool get isInConsultation => status == 'In Consultation';
  bool get isCompleted => status == 'Completed';
  bool get isCancelled => status == 'Cancelled';

  Color statusColor() {
    switch (status) {
      case 'Waiting':
        return const Color(0xFFF59E0B); // amber
      case 'In Consultation':
        return const Color(0xFF0F7C7B); // teal
      case 'Completed':
        return const Color(0xFF2E7D32); // green
      case 'Cancelled':
        return const Color(0xFFB3261E); // red
      default:
        return const Color(0xFF6B7A8D);
    }
  }
}

class BookAppointmentRequest {
  final int patientId;
  final int doctorId;
  final String apptDate; // ISO datetime

  BookAppointmentRequest({
    required this.patientId,
    required this.doctorId,
    required this.apptDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'apptDate': apptDate,
    };
  }
}

class UpdateAppointmentStatusRequest {
  final String status;
  UpdateAppointmentStatusRequest({required this.status});

  Map<String, dynamic> toJson() => {'status': status};
}

class AppointmentQueueParams {
  final int doctorId;
  final String date; // YYYY-MM-DD
  AppointmentQueueParams({required this.doctorId, required this.date});

  Map<String, dynamic> toQuery() => {'doctor_id': doctorId, 'date': date};
}
