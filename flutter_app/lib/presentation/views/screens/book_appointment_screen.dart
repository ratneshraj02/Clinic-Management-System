// Book a new appointment — POST /api/appointments.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme.dart';
import '../../../data/models/patient_model.dart';
import '../../viewmodels/appointment_viewmodel.dart';
import '../../viewmodels/patient_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

/// Illustrative doctors. In production these come from a /users endpoint.
/// Only id 2 (Dr. John Smith) is guaranteed to exist in the seeded backend
/// as a doctor role — IDs 3 and 4 are not doctors in the seed data.
class _Doctor {
  final int id;
  final String name;
  final String specialization;
  final double fee;
  _Doctor({required this.id, required this.name, required this.specialization, required this.fee});
}

/// Only the seeded doctor (id: 2) is guaranteed to exist in the backend.
final _doctors = [
  _Doctor(id: 2, name: 'Dr. John Smith', specialization: 'General Medicine', fee: 500),
];

class BookAppointmentScreen extends ConsumerStatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  ConsumerState<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  PatientModel? _patient;
  _Doctor? _doctor;
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  final _timeCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _timeCtrl.text = '${_time.hour}:${_time.minute.toString().padLeft(2, '0')}';
    _dateCtrl.text = '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(patientViewModelProvider.notifier).load();
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      initialDate: _date,
    );
    if (d != null && mounted) {
      setState(() => _date = d);
      _dateCtrl.text =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null && mounted) {
      setState(() => _time = t);
      _timeCtrl.text =
          '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    _timeCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  String _isoDateTime() {
    final dt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    return dt.toUtc().toIso8601String();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_patient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a patient'),
          backgroundColor: context.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }
    if (_doctor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a doctor'),
          backgroundColor: context.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    final vm = ref.read(appointmentViewModelProvider.notifier);
    final ok = await vm.book({
      'patientId': _patient!.id,
      'doctorId': _doctor!.id,
      'apptDate': _isoDateTime(),
    });
    if (ok != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Appointment booked! Token #${ok.tokenNo}'),
          backgroundColor: context.teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      context.go(Routes.patients);
    } else if (mounted) {
      final error = ref.read(appointmentViewModelProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error?.toString() ?? 'Failed to book appointment'),
          backgroundColor: context.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  InputDecoration _inputDecoration(BuildContext context, {
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: context.colorScheme.onSurfaceVariant),
      labelStyle: TextStyle(
        color: context.colorScheme.onSurfaceVariant,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.colorScheme.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(patientViewModelProvider).patients;
    final booking = ref.watch(appointmentViewModelProvider).isBooking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.patients),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Patient dropdown
            DropdownButtonFormField<PatientModel>(
              initialValue: _patient,
              decoration: _inputDecoration(
                context,
                label: 'Patient',
                icon: Icons.person_outline,
              ),
              items: patients
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text('${p.patientCode} - ${p.fullName}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _patient = v),
              validator: (v) => v == null ? 'Select a patient' : null,
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            // Doctor dropdown
            DropdownButtonFormField<_Doctor>(
              initialValue: _doctor,
              decoration: _inputDecoration(
                context,
                label: 'Doctor',
                icon: Icons.medical_services_outlined,
              ),
              items: _doctors
                  .map(
                    (d) => DropdownMenuItem(
                      value: d,
                      child: Text('${d.name} (${d.specialization}) - ${moneyDisplay(d.fee)}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _doctor = v),
              validator: (v) => v == null ? 'Select a doctor' : null,
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            // Appointment Date
            TextFormField(
              readOnly: true,
              controller: _dateCtrl,
              decoration: _inputDecoration(
                context,
                label: 'Appointment Date',
                icon: Icons.calendar_today,
              ),
              onTap: _pickDate,
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            // Time
            TextFormField(
              readOnly: true,
              decoration: _inputDecoration(
                context,
                label: 'Time',
                icon: Icons.access_time,
              ),
              controller: _timeCtrl,
              onTap: _pickTime,
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 24),
            ClinicButton(
              text: 'Book Appointment',
              onPressed: booking ? null : _submit,
              loading: booking,
              icon: Icons.calendar_today,
            ),
            const SizedBox(height: 12),
            ClinicOutlineButton(
              text: 'Cancel',
              onPressed: () => context.go(Routes.patients),
            ),
          ],
        ),
      ),
    );
  }
}
