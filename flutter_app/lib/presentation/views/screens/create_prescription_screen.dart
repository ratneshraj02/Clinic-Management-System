import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../viewmodels/prescription_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

class _MedicineItem {
  String name;
  String dosage;
  int durationDays;
  String notes;
  _MedicineItem(this.name, this.dosage, this.durationDays, this.notes);
}

class CreatePrescriptionScreen extends ConsumerStatefulWidget {
  final int appointmentId;
  const CreatePrescriptionScreen({super.key, required this.appointmentId});

  @override
  ConsumerState<CreatePrescriptionScreen> createState() =>
      _CreatePrescriptionScreenState();
}

class _CreatePrescriptionScreenState
    extends ConsumerState<CreatePrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bpCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  DateTime? _followUp;

  final _medicines = <_MedicineItem>[];

  @override
  void initState() {
    super.initState();
    _medicines.add(_MedicineItem("", "", 21, "")); // one empty row
  }

  @override
  void dispose() {
    _bpCtrl.dispose();
    _weightCtrl.dispose();
    _tempCtrl.dispose();
    _diagnosisCtrl.dispose();
    super.dispose();
  }

  void _addMedicine() =>
      setState(() => _medicines.add(_MedicineItem("", "", 32, "")));

  void _removeMedicine(int i) => setState(() => _medicines.removeAt(i));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // validate medicine rows
    for (final m in _medicines) {
      if (m.name.trim().isEmpty || m.dosage.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Fill in all medicine fields'),
            backgroundColor: context.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
        return;
      }
    }

    final body = {
      'appointmentId': widget.appointmentId,
      'bp': _bpCtrl.text.trim().isEmpty ? null : _bpCtrl.text.trim(),
      'weight': _weightCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_weightCtrl.text.trim()),
      'temp': _tempCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_tempCtrl.text.trim()),
      'diagnosis': _diagnosisCtrl.text.trim(),
      'followUpDate': _followUp != null
          ? AppDateUtils.startOfDayIso(_followUp!)
          : null,
      'items': _medicines.map((m) {
        return {
          'medicineName': m.name.trim(),
          'dosage': m.dosage.trim(),
          'durationDays': m.durationDays,
          'notes': m.notes.trim().isEmpty ? null : m.notes.trim(),
        };
      }).toList(),
    };

    final vm = ref.read(prescriptionViewModelProvider.notifier);
    final ok = await vm.create(body);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Prescription created successfully'),
          backgroundColor: context.teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      context.pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to create prescription'),
          backgroundColor: context.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  Widget _medicineRow(int index, _MedicineItem m) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                initialValue: m.name,
                onChanged: (v) => m.name = v,
                decoration: InputDecoration(
                  labelText: 'Medicine',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  labelStyle: TextStyle(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(color: context.colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: m.dosage,
                onChanged: (v) => m.dosage = v,
                decoration: InputDecoration(
                  labelText: 'Dosage',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  labelStyle: TextStyle(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(color: context.colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 90,
              child: TextFormField(
                initialValue: '${m.durationDays}',
                keyboardType: TextInputType.number,
                onChanged: (v) => m.durationDays = int.tryParse(v) ?? 5,
                decoration: InputDecoration(
                  labelText: 'Days',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  labelStyle: TextStyle(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(color: context.colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: m.notes,
                onChanged: (v) => m.notes = v,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  labelStyle: TextStyle(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(color: context.colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.remove_circle, color: context.colorScheme.error),
              onPressed: _medicines.length > 1
                  ? () => _removeMedicine(index)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final creating = ref.watch(prescriptionViewModelProvider).isCreating;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Prescription'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.queue),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _bpCtrl,
              decoration: InputDecoration(
                labelText: 'Blood Pressure (e.g. 120/80)',
                prefixIcon: Icon(Icons.monitor_heart_outlined),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.line_weight),
                      labelStyle: TextStyle(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: TextStyle(color: context.colorScheme.onSurface),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _tempCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Temp (°F)',
                      prefixIcon: Icon(Icons.thermostat_outlined),
                      labelStyle: TextStyle(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    style: TextStyle(color: context.colorScheme.onSurface),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _diagnosisCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Diagnosis',
                prefixIcon: Icon(Icons.medical_information_outlined),
                labelStyle: TextStyle(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              validator: (v) => Validators.required(v, field: 'Diagnosis'),
              style: TextStyle(color: context.colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.event, color: context.teal),
              title: const Text('Follow-up Date'),
              subtitle: Text(
                _followUp != null
                    ? DateFormat('d MMM yyyy').format(_followUp!)
                    : 'Not set',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  initialDate: _followUp ?? DateTime.now(),
                );
                if (d != null) setState(() => _followUp = d);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Medicines',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ..._medicines.asMap().entries.map(
              (e) => _medicineRow(e.key, e.value),
            ),
            const SizedBox(height: 8),
            ClinicOutlineButton(
              text: '+ Add Medicine',
              onPressed: _addMedicine,
            ),
            const SizedBox(height: 24),
            ClinicButton(
              text: 'Create Prescription',
              onPressed: creating ? null : _submit,
              loading: creating,
              icon: Icons.medication,
            ),
            const SizedBox(height: 12),
            ClinicOutlineButton(
              text: 'Cancel',
              onPressed: () => context.go(Routes.queue),
            ),
          ],
        ),
      ),
    );
  }
}
