import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/dashboard/dashboard_bloc.dart';
import '../../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DashboardFailure) {
            return Center(child: Text(state.message));
          }
          if (state is DashboardLoaded) {
            final s = state.stats;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    StatCard(title: 'Total Users', value: '${s.totalUsers}', color: Colors.blue),
                    StatCard(title: 'Present Today', value: '${s.presentToday}', color: Colors.green),
                    StatCard(title: 'Absent Today', value: '${s.absentToday}', color: Colors.red),
                  ],
                ),
                const SizedBox(height: 32),
                Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                const Text(
                  'Use the sidebar to register users, mark attendance, view reports, or change settings.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
