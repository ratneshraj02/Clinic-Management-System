// Adaptive shell: NavigationRail on desktop, BottomNavigationBar on mobile.
//
// Role-aware destinations. Leaf/action screens (add patient, book
// appointment, etc.) use a plain Scaffold instead.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/user_model.dart';
import '../../../presentation/viewmodels/auth_viewmodel.dart';
import './clinic_widgets.dart';

class _NavDestination {
  final String label;
  final IconData icon;
  final String route;
  _NavDestination({
    required this.label,
    required this.icon,
    required this.route,
  });
}

class ClinicScaffold extends ConsumerStatefulWidget {
  final Widget body;
  final String title;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;

  const ClinicScaffold({
    super.key,
    required this.body,
    required this.title,
    required this.currentIndex,
    required this.onIndexChanged,
  });

  @override
  ConsumerState<ClinicScaffold> createState() => _ClinicScaffoldState();
}

class _ClinicScaffoldState extends ConsumerState<ClinicScaffold> {
  List<_NavDestination> _destinations(UserModel? user) {
    if (user == null) return const [];
    if (user.isAdmin) {
      return [
        _NavDestination(
          label: 'Dashboard',
          icon: Icons.dashboard,
          route: Routes.dashboard,
        ),
        _NavDestination(
          label: 'Patients',
          icon: Icons.people,
          route: Routes.patients,
        ),
        _NavDestination(
          label: 'Bills',
          icon: Icons.receipt_long,
          route: Routes.bills,
        ),
        _NavDestination(
          label: 'Queue',
          icon: Icons.list_alt,
          route: Routes.queue,
        ),
      ];
    }
    if (user.isDoctor) {
      return [
        _NavDestination(
          label: 'Dashboard',
          icon: Icons.dashboard,
          route: Routes.dashboard,
        ),
        _NavDestination(
          label: 'Queue',
          icon: Icons.list_alt,
          route: Routes.queue,
        ),
      ];
    }
    // Reception
    return [
      _NavDestination(
        label: 'Dashboard',
        icon: Icons.dashboard,
        route: Routes.dashboard,
      ),
      _NavDestination(
        label: 'Patients',
        icon: Icons.people,
        route: Routes.patients,
      ),
      _NavDestination(
        label: 'Appointments',
        icon: Icons.calendar_today,
        route: Routes.bookAppointment,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 768;
    final destinations = _destinations(user);
    final current = widget.currentIndex.clamp(
      0,
      destinations.isEmpty ? 0 : destinations.length - 1,
    );

    final PreferredSizeWidget appBar = AppBar(
      title: Text(widget.title),
      actions: [
        if (user != null) ...[
          RoleBadge(role: user.role),
          const SizedBox(width: 12),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle, size: 28),
            tooltip: user.fullName,
            onSelected: (value) {
              if (value == 'logout') {
                ref.read(authViewModelProvider.notifier).logout();
                context.go(Routes.login);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 18,
                      color: Color(0xFF6B7A8D),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(user.fullName)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'role',
                child: Row(
                  children: [
                    const Icon(
                      Icons.work_outline,
                      size: 18,
                      color: Color(0xFF6B7A8D),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      user.role,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(
                      Icons.logout,
                      size: 18,
                      color: Color(0xFFB3261E),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Logout',
                      style: TextStyle(color: Color(0xFFB3261E)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );

    Widget body = widget.body;

    if (isDesktop) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 220,
              child: NavigationRail(
                selectedIndex: current,
                onDestinationSelected: (i) {
                  widget.onIndexChanged(i);
                  context.go(destinations[i].route);
                },
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.white,
                elevation: 1,
                groupAlignment: -0.9,
                destinations: destinations
                    .map(
                      (d) => NavigationRailDestination(
                        icon: Icon(d.icon, color: const Color(0xFF9FB0C0)),
                        selectedIcon: Icon(
                          d.icon,
                          color: const Color(0xFF0F7C7B),
                        ),
                        label: Text(d.label),
                      ),
                    )
                    .toList(),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: body,
              ),
            ),
          ],
        ),
      );
    }

    // Mobile
    return Scaffold(
      appBar: appBar,
      body: Padding(padding: const EdgeInsets.all(16), child: body),
      bottomNavigationBar: destinations.isEmpty
          ? null
          : BottomNavigationBar(
              currentIndex: current,
              onTap: (i) {
                widget.onIndexChanged(i);
                context.go(destinations[i].route);
              },
              items: destinations
                  .map(
                    (d) => BottomNavigationBarItem(
                      icon: Icon(d.icon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
