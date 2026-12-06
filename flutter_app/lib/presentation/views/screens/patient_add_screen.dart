// Register a new patient — POST /api/patients.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme.dart';
import '../../../core/utils/validators.dart';
import '../../viewmodels/patient_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

class PatientAddScreen extends ConsumerStatefulWidget {
  const PatientAddScreen({super.key});

  @override
  ConsumerState<PatientAddScreen> createState() => _PatientAddScreenState();
}

class _PatientAddScreenState extends ConsumerState<PatientAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String _gender = 'Male';
  String? _bloodGroup;

  final _genders = ['Male', 'Female', 'Other'];
  final _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    final body = {
      'fullName': _nameCtrl.text.trim(),
      'age': age,
      'gender': _gender,
      'phone': _phoneCtrl.text.trim(),
      'bloodGroup': _bloodGroup,
      'address': _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
    };

    final vm = ref.read(patientViewModelProvider.notifier);
    final ok = await vm.register(body);
    if (ok != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Patient registered successfully'),
          backgroundColor: context.teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      context.go(Routes.patients);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to register patient.'),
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
    final state = ref.watch(patientViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Patient'),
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
            TextFormField(
              controller: _nameCtrl,
              decoration: _inputDecoration(
                context,
                label: 'Full Name',
                icon: Icons.person_outline,
              ),
              validator: (v) => Validators.required(v, field: 'Full name'),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      context,
                      label: 'Age',
                      icon: Icons.cake_outlined,
                    ),
                    validator: (v) {
                      final e = Validators.required(v, field: 'Age');
                      if (e != null) return e;
                      if (int.tryParse(v!.trim()) == null) return 'Enter a valid age';
                      return null;
                    },
                    style: TextStyle(color: context.colorScheme.onSurface),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: _inputDecoration(
                      context,
                      label: 'Gender',
                      icon: Icons.transgender,
                    ),
                    items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (v) => setState(() => _gender = v!),
                    style: TextStyle(color: context.colorScheme.onSurface),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration(
                context,
                label: 'Phone',
                icon: Icons.phone_outlined,
              ),
              validator: (v) => Validators.phone(v),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _bloodGroup,
              decoration: _inputDecoration(
                context,
                label: 'Blood Group',
                icon: Icons.bloodtype,
              ),
              items: _bloodGroups.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _bloodGroup = v),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: _inputDecoration(
                context,
                label: 'Address',
                icon: Icons.location_on_outlined,
              ),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 24),
            ClinicButton(
              text: 'Register Patient',
              onPressed: state.isRegistering ? null : _submit,
              loading: state.isRegistering,
              icon: Icons.person_add,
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
