import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../blocs/reports/reports_bloc.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportType _type = ReportType.daily;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsBloc>().add(ReportsLoadRequested(_type));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Attendance Reports',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              DropdownButton<ReportType>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: ReportType.daily, child: Text('Daily')),
                  DropdownMenuItem(value: ReportType.weekly, child: Text('Weekly')),
                  DropdownMenuItem(value: ReportType.monthly, child: Text('Monthly')),
                ],
                onChanged: (v) {
                  setState(() => _type = v ?? ReportType.daily);
                  context.read<ReportsBloc>().add(ReportsLoadRequested(_type));
                },
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => context
                    .read<ReportsBloc>()
                    .add(ReportsLoadRequested(_type)),
                child: const Text('Load Report'),
              ),
              const SizedBox(width: 8),
              BlocBuilder<ReportsBloc, ReportsState>(
                builder: (context, state) {
                  if (state is! ReportsLoaded || state.records.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return ElevatedButton(
                    onPressed: () {
                      final csv = ReportsBloc.formatCsv(state.records);
                      SharePlus.instance.share(ShareParams(text: csv, subject: 'Attendance Report'));
                    },
                    child: const Text('Export CSV'),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<ReportsBloc, ReportsState>(
              builder: (context, state) {
                if (state is ReportsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ReportsFailure) {
                  return Center(child: Text(state.message));
                }
                if (state is ReportsLoaded) {
                  if (state.records.isEmpty) {
                    return const Center(child: Text('No records found'));
                  }
                  final df = DateFormat('yyyy-MM-dd');
                  final tf = DateFormat('HH:mm');
                  return ListView.separated(
                    itemCount: state.records.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final r = state.records[i];
                      return ListTile(
                        title: Text(r.userName ?? 'Unknown'),
                        subtitle: Text(
                          '${r.employeeId ?? ""} · ${r.department ?? ""}',
                        ),
                        trailing: Text(
                          '${df.format(r.attendanceDate)} ${tf.format(r.checkInTime)}\n'
                          '${(r.confidence * 100).toStringAsFixed(0)}%',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  );
                }
                return const Center(
                  child: Text('Select report type and tap Load Report'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
