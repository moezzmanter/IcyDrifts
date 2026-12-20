import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/reservation_viewmodel.dart';
import 'events/events_screen.dart';
import 'profile/profile_screen.dart';
import 'reservations/reservations_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    EventsScreen(),
    ReservationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final reservationCount = context.select<ReservationViewModel, int>(
      (vm) => vm.reservations.length,
    );

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Événements',
          ),
          NavigationDestination(
            icon: reservationCount > 0
                ? Badge.count(
                    count: reservationCount,
                    child: const Icon(Icons.confirmation_number_outlined),
                  )
                : const Icon(Icons.confirmation_number_outlined),
            selectedIcon: reservationCount > 0
                ? Badge.count(
                    count: reservationCount,
                    child: const Icon(Icons.confirmation_number_rounded),
                  )
                : const Icon(Icons.confirmation_number_rounded),
            label: 'Réservations',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
