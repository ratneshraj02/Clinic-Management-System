// Role-based dashboard with live summary counts and quick action cards.
import 'package:clinic_app/core/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/user_model.dart';
import '../../viewmodels/appointment_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/bill_viewmodel.dart';
import '../../viewmodels/patient_viewmodel.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/clinic_widgets.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSummary());
  }

  /// Load the counts shown on the stat cards, respecting role permissions.
  void _loadSummary() {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    ref.read(patientViewModelProvider.notifier).load();

    if (user.isDoctor) {
      ref
          .read(appointmentViewModelProvider.notifier)
          .loadQueue(user.id, AppDateUtils.inputDate(DateTime.now()));
    }
    if (user.isAdmin) {
      ref.read(billViewModelProvider.notifier).load();
    }
  }

  String _displayName(UserModel user) {
    if (user.fullName.length > 22) {
      return '${user.fullName.substring(0, 22)}…';
    }
    return user.fullName;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final patients = ref.watch(patientViewModelProvider);
    final appointments = ref.watch(appointmentViewModelProvider);
    final bills = ref.watch(billViewModelProvider);

    final pendingBills = bills.bills
        .where((b) => b.paymentStatus.toLowerCase() != 'paid')
        .length;

    return ClinicScaffold(
      body: user == null
          ? const ClinicEmpty(
              icon: Icons.logout,
              title: 'Not logged in',
              subtitle: 'Please sign in to view the dashboard.',
            )
          : ListView(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColor.stateIndigo.withAlpha(70),
                      child: const Icon(
                        Icons.local_hospital,
                        color: AppColor.trueCobalt,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${_displayName(user)}',
                            style: Theme.of(context).textTheme.titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColor.inkBlack,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Here is what is happening at the clinic today.',
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(color: const Color(0xFF6B7A8D)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Overview',
                  subtitle: 'Live counts from the clinic API',
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 720;
                    final cards = [
                      StatCard(
                        title: 'Total Patients',
                        value: '${patients.patients.length}',
                        icon: Icons.people_outline,
                        color: const Color(0xFF0F7C7B),
                        subtitle: patients.isLoading ? 'Loading…' : null,
                      ),
                      StatCard(
                        title: "Today's Appointments",
                        value: '${appointments.queue.length}',
                        icon: Icons.calendar_today,
                        color: const Color(0xFFF59E0B),
                        subtitle: appointments.isLoading ? 'Loading…' : null,
                      ),
                      StatCard(
                        title: 'Pending Bills',
                        value: user.isAdmin ? '$pendingBills' : '—',
                        icon: Icons.receipt_outlined,
                        color: const Color(0xFF6D28D9),
                        subtitle: user.isAdmin ? null : 'Admin only',
                      ),
                    ];
                    if (wide) {
                      return Row(
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(child: cards[i]),
                          ],
                        ],
                      );
                    }
                    return Column(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          cards[i],
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 26),
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                _buildQuickActions(user),
                const SizedBox(height: 24),
              ],
            ),
      title: 'Dashboard',
      currentIndex: _index,
      onIndexChanged: (i) => setState(() => _index = i),
    );
  }

  Widget _buildQuickActions(UserModel user) {
    final List<_Action> actions;
    if (user.isAdmin) {
      actions = [
        _Action(
          'Manage Patients',
          Icons.people,
          () => context.go(Routes.patients),
          const Color(0xFF0F7C7B),
        ),
        _Action(
          'View Bills',
          Icons.receipt_long,
          () => context.go(Routes.bills),
          const Color(0xFF6D28D9),
        ),
        _Action(
          'Appointment Queue',
          Icons.list_alt,
          () => context.go(Routes.queue),
          const Color(0xFFF59E0B),
        ),
      ];
    } else if (user.isDoctor) {
      actions = [
        _Action(
          "Today's Queue",
          Icons.list_alt,
          () => context.go(Routes.queue),
          const Color(0xFF0F7C7B),
        ),
        _Action(
          'Register Patient',
          Icons.person_add,
          () => context.go(Routes.addPatient),
          const Color(0xFFF59E0B),
        ),
        _Action(
          'View Patients',
          Icons.people,
          () => context.go(Routes.patients),
          const Color(0xFF6D28D9),
        ),
      ];
    } else {
      actions = [
        _Action(
          'Register Patient',
          Icons.person_add,
          () => context.go(Routes.addPatient),
          const Color(0xFF0F7C7B),
        ),
        _Action(
          'Book Appointment',
          Icons.calendar_today,
          () => context.go(Routes.bookAppointment),
          const Color(0xFFF59E0B),
        ),
        _Action(
          'View Queue',
          Icons.list_alt,
          () => context.go(Routes.queue),
          const Color(0xFF6D28D9),
        ),
      ];
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cross = constraints.maxWidth >= 720 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: actions.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            mainAxisExtent: 132,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (_, i) => _ActionCard(actions[i]),
        );
      },
    );
  }
}

class _Action {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  _Action(this.title, this.icon, this.onTap, this.color);
}

class _ActionCard extends StatelessWidget {
  final _Action action;
  const _ActionCard(this.action);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: action.color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                action.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B2733),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
