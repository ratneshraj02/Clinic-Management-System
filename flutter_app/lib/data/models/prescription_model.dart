// Prescription and its medicine items.
class PrescriptionModel {
  final int id;
  final int appointmentId;
  final String? bp;
  final double? weight;
  final double? temp;
  final String diagnosis;
  final String? followUpDate;
  final String? createdAt;
  final List<PrescriptionItemModel> items;

  PrescriptionModel({
    required this.id,
    required this.appointmentId,
    this.bp,
    this.weight,
    this.temp,
    required this.diagnosis,
    this.followUpDate,
    this.createdAt,
    this.items = const [],
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List? ?? const [];
    return PrescriptionModel(
      id: _toInt(json['id']),
      appointmentId: _toInt(json['appointmentId']),
      bp: json['bp'] as String?,
      weight: _toDouble(json['weight']),
      temp: _toDouble(json['temp']),
      diagnosis: json['diagnosis'] as String? ?? '',
      followUpDate: json['followUpDate'] as String?,
      createdAt: json['createdAt'] as String?,
      items: itemsRaw.map((e) => PrescriptionItemModel.fromJson(e)).toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

class PrescriptionItemModel {
  final int? id;
  final int prescriptionId;
  final String medicineName;
  final String dosage;
  final int durationDays;
  final String? notes;

  PrescriptionItemModel({
    this.id,
    required this.prescriptionId,
    required this.medicineName,
    required this.dosage,
    required this.durationDays,
    this.notes,
  });

  factory PrescriptionItemModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionItemModel(
      id: PrescriptionModel._toInt(json['id']),
      prescriptionId: PrescriptionModel._toInt(json['prescriptionId']),
      medicineName: json['medicineName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      durationDays: PrescriptionModel._toInt(json['durationDays']),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicineName': medicineName,
      'dosage': dosage,
      'durationDays': durationDays,
      'notes': notes,
    };
  }
}

class CreatePrescriptionRequest {
  final int appointmentId;
  final String? bp;
  final double? weight;
  final double? temp;
  final String diagnosis;
  final String? followUpDate; // ISO datetime
  final List<PrescriptionItemRequest> items;

  CreatePrescriptionRequest({
    required this.appointmentId,
    this.bp,
    this.weight,
    this.temp,
    required this.diagnosis,
    this.followUpDate,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'appointmentId': appointmentId,
      'bp': bp,
      'weight': weight,
      'temp': temp,
      'diagnosis': diagnosis,
      'followUpDate': followUpDate,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}

class PrescriptionItemRequest {
  final String medicineName;
  final String dosage;
  final int durationDays;
  final String? notes;

  PrescriptionItemRequest({
    required this.medicineName,
    required this.dosage,
    required this.durationDays,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'medicineName': medicineName,
      'dosage': dosage,
      'durationDays': durationDays,
      'notes': notes,
    };
  }
}

class CreatePrescriptionResponse {
  final int prescriptionId;
  final int appointmentId;
  final String status;

  CreatePrescriptionResponse({
    required this.prescriptionId,
    required this.appointmentId,
    required this.status,
  });

  factory CreatePrescriptionResponse.fromJson(Map<String, dynamic> json) {
    return CreatePrescriptionResponse(
      prescriptionId: PrescriptionModel._toInt(json['prescriptionId']),
      appointmentId: PrescriptionModel._toInt(json['appointmentId']),
      status: json['status'] as String? ?? '',
    );
  }
}
