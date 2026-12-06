// Application routes (go_router).
//
// Protected screens guard authentication inside their own initState so the
// router stays simple and works uniformly on mobile + desktop.
import 'package:clinic_app/presentation/views/screens/appointment_queue_screen.dart';
import 'package:clinic_app/presentation/views/screens/bill_generate_screen.dart';
import 'package:clinic_app/presentation/views/screens/bill_list_screen.dart';
import 'package:clinic_app/presentation/views/screens/book_appointment_screen.dart';
import 'package:clinic_app/presentation/views/screens/create_prescription_screen.dart';
import 'package:clinic_app/presentation/views/screens/dashboard_screen.dart';
import 'package:clinic_app/presentation/views/screens/login_screen.dart';
import 'package:clinic_app/presentation/views/screens/patient_add_screen.dart';
import 'package:clinic_app/presentation/views/screens/patient_list_screen.dart';
import 'package:clinic_app/presentation/views/screens/view_prescription_screen.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';

class AppRoutes {
  AppRoutes._();

  static GoRouter router({String initialLocation = Routes.login}) {
    return GoRouter(
      initialLocation: initialLocation,
      debugLogDiagnostics: false,
      routes: [
        GoRoute(
          path: Routes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: Routes.dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: Routes.patients,
          builder: (context, state) => const PatientListScreen(),
        ),
        GoRoute(
          path: Routes.addPatient,
          builder: (context, state) => const PatientAddScreen(),
        ),
        GoRoute(
          path: Routes.bookAppointment,
          builder: (context, state) => const BookAppointmentScreen(),
        ),
        GoRoute(
          path: Routes.queue,
          builder: (context, state) => const AppointmentQueueScreen(),
        ),
        GoRoute(
          path: Routes.createPrescription,
          builder: (context, state) {
            final id =
                int.tryParse(state.pathParameters['appointmentId'] ?? '') ?? 0;
            return CreatePrescriptionScreen(appointmentId: id);
          },
        ),
        GoRoute(
          path: Routes.viewPrescription,
          builder: (context, state) {
            final id =
                int.tryParse(state.pathParameters['appointmentId'] ?? '') ?? 0;
            return ViewPrescriptionScreen(appointmentId: id);
          },
        ),
        GoRoute(
          path: Routes.generateBill,
          builder: (context, state) {
            final id =
                int.tryParse(state.pathParameters['appointmentId'] ?? '') ?? 0;
            return GenerateBillScreen(appointmentId: id);
          },
        ),
        GoRoute(
          path: Routes.bills,
          builder: (context, state) => const BillListScreen(),
        ),
      ],
    );
  }
}
