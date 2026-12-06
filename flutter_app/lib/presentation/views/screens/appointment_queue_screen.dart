// Doctor's daily appointment queue with status flow:
// Waiting → In Consultation → Completed / Cancelled — PATCH /api/appointments/:id/status.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/date_utils.dart' as app_date;
import '../../../data/models/appointment_model.dart';
import '../../viewmodels/appointment_viewmodel.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/clinic_widgets.dart';

class AppointmentQueueScreen extends ConsumerStatefulWidget {
  const AppointmentQueueScreen({super.key});

  @override
  ConsumerState<AppointmentQueueScreen> createState() =>
      _AppointmentQueueScreenState();
}

class _AppointmentQueueScreenState extends ConsumerState<AppointmentQueueScreen> {
  int _doctorId = 2; // default to seeded doctor
  DateTime _date = DateTime.now();
  int _index = 1; // "Queue" section index for doctors

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    ref.read(appointmentViewModelProvider.notifier).loadQueue(
          _doctorId,
          app_date.AppDateUtils.inputDate(_date),
        );
  }

  Future<void> _changeStatus(AppointmentModel appt, String newStatus) async {
    final ok = await ref
        .read(appointmentViewModelProvider.notifier)
        .updateStatus(appt.id, newStatus);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update status'),
          backgroundColor: Color(0xFFB3261E),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentViewModelProvider);

    return ClinicScaffold(
      body: Column(
        children: [
          // Controls: doctor + date
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Doctor:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _doctorId,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      items: const [
                        DropdownMenuItem(value: 2, child: Text('Dr. John Smith')),
                        DropdownMenuItem(value: 3, child: Text('Dr. Sarah Wilson')),
                        DropdownMenuItem(value: 4, child: Text('Dr. Mike Ross')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _doctorId = v);
                          _load();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Date',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      subtitle: Text(DateFormat('EEE, d MMM yyyy').format(_date)),
                      trailing: const Icon(Icons.calendar_today, size: 20),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                          initialDate: _date,
                        );
                        if (d != null) {
                          setState(() => _date = d);
                          _load();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: state.isLoading
                ? const ClinicLoading()
                : state.error != null
                    ? ClinicError(message: state.error.toString(), onRetry: _load)
                    : state.queue.isEmpty
                        ? ClinicEmpty(
                            icon: Icons.list_alt,
                            title: 'No appointments',
                            subtitle:
                                'No appointments for ${DateFormat('d MMM yyyy').format(_date)}.',
                          )
                        : ListView.builder(
                            itemCount: state.queue.length,
                            itemBuilder: (_, i) => _QueueRow(
                              appt: state.queue[i],
                              onStatusChanged: _changeStatus,
                            ),
                          ),
          ),
          if (state.message != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xFF0F7C7B).withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF0F7C7B), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.message!,
                      style: const TextStyle(color: Color(0xFF0F7C7B), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      title: 'Appointment Queue',
      currentIndex: _index,
      onIndexChanged: (i) => setState(() => _index = i),
    );
  }
}

class _QueueRow extends StatelessWidget {
  final AppointmentModel appt;
  final void Function(AppointmentModel, String) onStatusChanged;
  const _QueueRow({required this.appt, required this.onStatusChanged});

  @override
  Widget build(BuildContext context) {
    return ClinicListTile(
      leading: CircleAvatar(
        backgroundColor: appt.statusColor().withValues(alpha: 0.15),
        child: Text(
          '#${appt.tokenNo}',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: appt.statusColor(),
            fontSize: 14,
          ),
        ),
      ),
      title: Text(
        appt.patientFullName ?? 'Patient',
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2733)),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${appt.patientCode ?? ''}  •  ${appt.patientAge ?? ''} yrs',
            style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${dateTimeDisplay(appt.apptDate)}  •  ${appt.patientPhone ?? ''}',
            style: const TextStyle(color: Color(0xFF9FB0C0), fontSize: 12),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          StatusPill(status: appt.status),
          const SizedBox(height: 8),
          _ActionButtons(appt: appt, onStatusChanged: onStatusChanged),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final AppointmentModel appt;
  final void Function(AppointmentModel, String) onStatusChanged;
  const _ActionButtons({required this.appt, required this.onStatusChanged});

  @override
  Widget build(BuildContext context) {
    if (appt.isWaiting) {
      return SizedBox(
        width: 150,
        child: ClinicButton(
          text: 'Start Consultation',
          onPressed: () => onStatusChanged(appt, 'In Consultation'),
          fullWidth: true,
        ),
      );
    }
    if (appt.isInConsultation) {
      return Row(
        children: [
          ClinicOutlineButton(
            text: 'Complete',
            onPressed: () => onStatusChanged(appt, 'Completed'),
          ),
          const SizedBox(width: 8),
          ClinicOutlineButton(
            text: 'Cancel',
            onPressed: () => onStatusChanged(appt, 'Cancelled'),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
