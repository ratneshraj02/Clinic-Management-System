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
      id: (json['id'] as num).toInt(),
      appointmentId: (json['appointmentId'] as num).toInt(),
      bp: json['bp'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
      temp: (json['temp'] as num?)?.toDouble(),
      diagnosis: json['diagnosis'] as String? ?? '',
      followUpDate: json['followUpDate'] as String?,
      createdAt: json['createdAt'] as String?,
      items: itemsRaw.map((e) => PrescriptionItemModel.fromJson(e)).toList(),
    );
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
      id: (json['id'] as num?)?.toInt(),
      prescriptionId: (json['prescriptionId'] as num).toInt(),
      medicineName: json['medicineName'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
      durationDays: (json['durationDays'] as num).toInt(),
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
      prescriptionId: (json['prescriptionId'] as num).toInt(),
      appointmentId: (json['appointmentId'] as num).toInt(),
      status: json['status'] as String? ?? '',
    );
  }
}
