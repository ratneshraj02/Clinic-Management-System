
import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000/api';
    }
    return 'http://localhost:4000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 30);


  // Shared preferences keys.
  static const String tokenKey = 'clinic_auth_token';
  static const String userKey = 'clinic_current_user';
  static const String rememberMeKey = 'clinic_remember_me';


  static const Map<String, String> seedAccounts = {
    'admin@clinic.com': 'admin123  (Admin)',
    'doctor@clinic.com': 'doctor123  (Doctor)',
    'reception@clinic.com': 'reception123  (Reception)',
  };

  static const int pageSize = 20;
}


class Routes {
  Routes._();
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const patients = '/patients';
  static const addPatient = '/patients/add';
  static const bookAppointment = '/appointments/book';
  static const queue = '/appointments/queue';
  static const createPrescription = '/prescriptions/create/:appointmentId';
  static const viewPrescription = '/prescriptions/view/:appointmentId';
  static const generateBill = '/bills/generate/:appointmentId';
  static const bills = '/bills/list';
}
