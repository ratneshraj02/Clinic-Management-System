// Patient profile.
class PatientModel {
  final int id;
  final String patientCode;
  final String fullName;
  final int age;
  final String gender;
  final String phone;
  final String? bloodGroup;
  final String? address;
  final String? createdAt;

  PatientModel({
    required this.id,
    required this.patientCode,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.phone,
    this.bloodGroup,
    this.address,
    this.createdAt,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: (json['id'] as num).toInt(),
      patientCode: json['patientCode'] as String? ?? json['patient_code'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      age: (json['age'] as num).toInt(),
      gender: json['gender'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      bloodGroup: json['bloodGroup'] as String?,
      address: json['address'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'address': address,
    };
  }
}

class RegisterPatientRequest {
  final String fullName;
  final int age;
  final String gender;
  final String phone;
  final String? bloodGroup;
  final String? address;

  RegisterPatientRequest({
    required this.fullName,
    required this.age,
    required this.gender,
    required this.phone,
    this.bloodGroup,
    this.address,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'address': address,
    };
  }
}

class PatientSearchParams {
  final String? search;
  PatientSearchParams({this.search});

  Map<String, dynamic> toQuery() {
    final q = <String, dynamic>{};
    if (search != null && search!.isNotEmpty) q['search'] = search;
    return q;
  }
}
