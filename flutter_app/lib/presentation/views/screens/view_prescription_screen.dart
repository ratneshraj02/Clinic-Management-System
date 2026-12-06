// View a prescription and its medicine items — GET /api/prescriptions/appointment/:id.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/prescription_model.dart';
import '../../viewmodels/prescription_viewmodel.dart';
import '../widgets/clinic_widgets.dart';

class ViewPrescriptionScreen extends ConsumerStatefulWidget {
  final int appointmentId;
  const ViewPrescriptionScreen({super.key, required this.appointmentId});

  @override
  ConsumerState<ViewPrescriptionScreen> createState() => _ViewPrescriptionScreenState();
}

class _ViewPrescriptionScreenState extends ConsumerState<ViewPrescriptionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(prescriptionViewModelProvider.notifier).loadByAppointment(widget.appointmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(prescriptionViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prescription'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.queue),
        ),
      ),
      body: state.isLoading
          ? const ClinicLoading()
          : state.error != null
              ? ClinicError(message: state.error.toString(), onRetry: () {
                  ref.read(prescriptionViewModelProvider.notifier).loadByAppointment(widget.appointmentId);
                })
              : state.prescription == null
                  ? const ClinicEmpty(
                      icon: Icons.description,
                      title: 'No prescription',
                      subtitle: 'No prescription found for this appointment.',
                    )
                  : _buildPrescription(state.prescription!),
    );
  }

  Widget _buildPrescription(PrescriptionModel p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.medication, color: Color(0xFF0F7C7B), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Vitals', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF6B7A8D))),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _VitalChip(label: 'BP', value: p.bp ?? '-'),
                                const SizedBox(width: 10),
                                _VitalChip(label: 'Weight', value: '${p.weight ?? '-'} kg'),
                                const SizedBox(width: 10),
                                _VitalChip(label: 'Temp', value: '${p.temp ?? '-'} °F'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Diagnosis', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF6B7A8D))),
                  const SizedBox(height: 4),
                  Text(p.diagnosis, style: const TextStyle(fontSize: 16, color: Color(0xFF1B2733))),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(label: 'Follow-up', value: dateDisplay(p.followUpDate)),
                      const SizedBox(width: 10),
                      _InfoChip(label: 'Created', value: dateDisplay(p.createdAt)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Medicines', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF1B2733))),
          const SizedBox(height: 10),
          if (p.items.isEmpty)
            const ClinicEmpty(icon: Icons.medication, title: 'No medicines', subtitle: 'No items in this prescription.')
          else
            ...p.items.asMap().entries.map((e) {
              final it = e.value;
              return ClinicListCard(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF0F7C7B).withValues(alpha: 0.15),
                  child: Text('${e.key + 1}', style: const TextStyle(color: Color(0xFF0F7C7B), fontWeight: FontWeight.w700)),
                ),
                title: Text(it.medicineName, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  '${it.dosage}  •  ${it.durationDays} day${it.durationDays > 1 ? 's' : ''}',
                  style: const TextStyle(color: Color(0xFF6B7A8D)),
                ),
                trailing: (it.notes ?? '').isNotEmpty
                    ? Text(it.notes ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF9FB0C0)))
                    : null,
              );
            }),
        ],
      ),
    );
  }
}

class _VitalChip extends StatelessWidget {
  final String label, value;
  const _VitalChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7A8D))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B2733))),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7A8D))),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2733))),
      ],
    );
  }
}
