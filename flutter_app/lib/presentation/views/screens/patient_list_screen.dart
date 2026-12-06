// Patient list with search and add.
import 'package:clinic_app/core/constants/app_color.dart';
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
                : LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount;

                      if (constraints.maxWidth < 600) {
                        crossAxisCount = 1;
                      } else if (constraints.maxWidth < 900) {
                        crossAxisCount = 2;
                      } else {
                        crossAxisCount = 3;
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.patients.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 300,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.5,
                            ),
                        itemBuilder: (_, i) =>
                            _PatientCard(patient: state.patients[i]),
                      );
                    },
                  ),
          ),
          if (state.message != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColor.trueCobalt,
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
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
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

class _PatientCard extends StatelessWidget {
  final PatientModel patient;
  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return ClinicListCard(
      leading: CircleAvatar(
        backgroundColor: AppColor.trueCobalt.withValues(alpha: 0.55),
        child: const Icon(Icons.person, color: Color(0xFF0F7C7B)),
      ),
      title: Text(
        patient.fullName,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF1B2733),
        ),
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
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1B2733),
            ),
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
