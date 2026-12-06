// Patient list with search and add.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/patient_model.dart';
import '../../viewmodels/patient_viewmodel.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/clinic_widgets.dart';

class PatientListScreen extends ConsumerStatefulWidget {
  const PatientListScreen({super.key});

  @override
  ConsumerState<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends ConsumerState<PatientListScreen> {
  final _searchCtrl = TextEditingController();
  int _index = 1; // Patients section

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(patientViewModelProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(patientViewModelProvider);

    return ClinicScaffold(
      body: Column(
        children: [
          ClinicSearchField(
            controller: _searchCtrl,
            onChanged: (v) {
              ref.read(patientViewModelProvider.notifier).load(search: v);
            },
            hint: 'Search by name, phone or patient code',
          ),
          const SizedBox(height: 16),
          Expanded(
            child: state.isLoading
                ? const ClinicLoading()
                : state.error != null
                    ? ClinicError(message: state.error.toString(), onRetry: _reload)
                    : state.patients.isEmpty
                        ? ClinicEmpty(
                            icon: Icons.people_outline,
                            title: 'No patients',
                            subtitle: 'Register your first patient to get started.',
                          )
                        : ListView.builder(
                            itemCount:
                                state.patients.length + (state.message != null ? 1 : 0),
                            itemBuilder: (_, i) {
                              if (i == state.patients.length) {
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  color: context.teal.withValues(alpha: 0.1),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Color(0xFF0F7C7B),
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.message!,
                                          style: const TextStyle(
                                              color: Color(0xFF0F7C7B),
                                              fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return _PatientRow(patient: state.patients[i]);
                            },
                          ),
          ),
        ],
      ),
      title: 'Patients',
      currentIndex: _index,
      onIndexChanged: (i) => setState(() => _index = i),
    );
  }

  void _reload() {
    ref.read(patientViewModelProvider.notifier).load(search: _searchCtrl.text);
  }
}

class _PatientRow extends StatelessWidget {
  final PatientModel patient;
  const _PatientRow({required this.patient});

  @override
  Widget build(BuildContext context) {
    return ClinicListCard(
      leading: CircleAvatar(
        backgroundColor: context.teal.withValues(alpha: 0.15),
        child: const Icon(Icons.person, color: Color(0xFF0F7C7B)),
      ),
      title: Text(
        patient.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2733)),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${patient.patientCode}  •  ${patient.age} yrs  •  ${patient.gender}',
            style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            patient.phone,
            style: const TextStyle(color: Color(0xFF6B7A8D), fontSize: 13),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            patient.bloodGroup ?? '-',
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B2733)),
          ),
          const SizedBox(height: 4),
          Text(
            dateDisplay(patient.createdAt),
            style: const TextStyle(color: Color(0xFF9FB0C0), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
