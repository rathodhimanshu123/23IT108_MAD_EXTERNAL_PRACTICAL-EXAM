import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/job_application_provider.dart';
import '../../models/job_application_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'job_application_screen.dart';

class ApplicationListScreen extends StatelessWidget {
  const ApplicationListScreen({super.key});

  String _formatStatus(ApplicationStatus s) {
    String name = s.name;
    if (name == 'interviewScheduled') return 'Interview Scheduled';
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobApplicationProvider>();
    final apps = provider.allApplications;

    return Scaffold(
      backgroundColor: AppTheme.bgPurple,
      body: Column(
        children: [
          const SizedBox(height: 60),
          _buildHeader(),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
              ),
              child: apps.isEmpty 
                ? const EmptyState(
                    icon: Icons.work_history_rounded,
                    title: 'No Applications Yet',
                    subtitle: 'Your job tracking journey starts here. Add your first application!',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(30),
                    itemCount: apps.length,
                    itemBuilder: (context, index) => _buildAppCard(context, apps[index], provider),
                  ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JobApplicationScreen())),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(Icons.work_rounded, color: Colors.white, size: 48),
        SizedBox(height: 8),
        Text('Job Applications', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Manage your career progress', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }

  Widget _buildAppCard(BuildContext context, JobApplication app, JobApplicationProvider provider) {
    final statusColor = AppTheme.statusColor(app.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: statusColor.withValues(alpha: 0.1), child: Text(app.companyName[0], style: TextStyle(color: statusColor, fontWeight: FontWeight.bold))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.companyName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(app.jobRole, style: const TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(_formatStatus(app.status), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DateFormat('MMM dd, yyyy').format(app.dateApplied), style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.edit_rounded, size: 20, color: AppTheme.primary), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => JobApplicationScreen(application: app)))),
                  IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent), onPressed: () => provider.deleteApplication(app.id)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
