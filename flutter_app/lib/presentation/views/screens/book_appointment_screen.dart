// Book a new appointment — POST /api/appointments.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../data/models/patient_model.dart';
import '../../viewmodels/appointment_viewmodel.dart';
import '../../viewmodels/patient_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

/// Illustrative doctors. In production these come from a /users endpoint.
/// Only id 2 (Dr. John Smith) is guaranteed to exist in the seeded backend.
class _Doctor {
  final int id;
  final String name;
  final String specialization;
  final double fee;
  _Doctor({required this.id, required this.name, required this.specialization, required this.fee});
}

final _doctors = [
  _Doctor(id: 2, name: 'Dr. John Smith', specialization: 'General Medicine', fee: 500),
  _Doctor(id: 3, name: 'Dr. Sarah Wilson', specialization: 'Pediatrics', fee: 400),
  _Doctor(id: 4, name: 'Dr. Mike Ross', specialization: 'Cardiology', fee: 600),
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

  @override
  void initState() {
    super.initState();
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
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  String _isoDateTime() {
    final dt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    return dt.toUtc().toIso8601String();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_patient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a patient'), backgroundColor: Color(0xFFB3261E)),
      );
      return;
    }
    if (_doctor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a doctor'), backgroundColor: Color(0xFFB3261E)),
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
          backgroundColor: const Color(0xFF0F7C7B),
        ),
      );
      context.pop(ok);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to book appointment'), backgroundColor: Color(0xFFB3261E)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(patientViewModelProvider).patients;
    final booking = ref.watch(appointmentViewModelProvider).isBooking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Patient dropdown
            DropdownButtonFormField<PatientModel>(
              initialValue: _patient,
              decoration: const InputDecoration(
                labelText: 'Patient',
                prefixIcon: Icon(Icons.person_outline),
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
            ),
            const SizedBox(height: 12),
            // Doctor dropdown
            DropdownButtonFormField<_Doctor>(
              initialValue: _doctor,
              decoration: const InputDecoration(
                labelText: 'Doctor',
                prefixIcon: Icon(Icons.medical_services_outlined),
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
            ),
            const SizedBox(height: 12),
            // Date
            ListTile(
              leading: const Icon(Icons.calendar_today, color: Color(0xFF0F7C7B)),
              title: const Text('Appointment Date'),
              subtitle: Text(DateFormat('EEE, d MMM yyyy').format(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.access_time, color: Color(0xFF0F7C7B)),
              title: const Text('Time'),
              subtitle: Text(_time.format(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickTime,
            ),
            const SizedBox(height: 24),
            ClinicButton(
              text: 'Book Appointment',
              onPressed: booking ? null : _submit,
              loading: booking,
              icon: Icons.calendar_today,
            ),
            const SizedBox(height: 12),
            ClinicOutlineButton(text: 'Cancel', onPressed: () => context.pop()),
          ],
        ),
      ),
    );
  }
}
