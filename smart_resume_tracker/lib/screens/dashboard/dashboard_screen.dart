import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/job_application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/job_application_model.dart';
import '../../models/resume_model.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<JobApplicationProvider>();
    final resumeProvider = context.watch<ResumeProvider>();
    final statusMap = appProvider.statusDistribution;
    final resumes = resumeProvider.resumes;

    return Scaffold(
      backgroundColor: AppTheme.bgPurple,
      body: Column(
        children: [
          const SizedBox(height: 60),
          _buildTopBranding(),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Application Insights', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 24),
                    _buildStatGrid(appProvider, resumeProvider),
                    const SizedBox(height: 32),

                    const Text('Status Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    _buildAnalysisSection(statusMap),
                    
                    const SizedBox(height: 32),
                    // --- NEW RESUME ANALYSIS SECTION ---
                    const Text('Resume Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    _buildResumeAnalysis(resumes),

                    const SizedBox(height: 32),
                    const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    ...appProvider.recentApplications.map((app) => _buildRecentItem(app)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBranding() {
    return const Column(
      children: [
        Icon(Icons.auto_graph_rounded, color: Colors.white, size: 48),
        SizedBox(height: 8),
        Text('Smart Resume', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Tracker Dashboard', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }

  Widget _buildStatGrid(JobApplicationProvider app, ResumeProvider res) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildStatCard('Jobs Applied', app.totalApplications.toString(), Icons.business_center_rounded, AppTheme.primary),
        _buildStatCard('Total Resumes', res.resumes.length.toString(), Icons.description_rounded, Colors.orange),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildAnalysisSection(Map<ApplicationStatus, int> distribution) {
    final hasData = distribution.values.any((v) => v > 0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 120,
              child: hasData ? PieChart(
                PieChartData(
                  sectionsSpace: 4, centerSpaceRadius: 25,
                  sections: distribution.entries.map((e) => PieChartSectionData(color: AppTheme.statusColor(e.key), value: e.value.toDouble(), title: '', radius: 15)).toList(),
                ),
              ) : const Center(child: Icon(Icons.pie_chart_outline_rounded, color: AppTheme.divider, size: 40)),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: distribution.entries.map((e) {
                if (e.value == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: AppTheme.statusColor(e.key), shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(e.key.name.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textGrey))),
                      Text(e.value.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResumeAnalysis(List<Resume> resumes) {
    if (resumes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(24)),
        child: const Text('Build a resume to see analysis', style: TextStyle(color: AppTheme.textGrey, fontSize: 13), textAlign: TextAlign.center),
      );
    }

    int totalSkills = 0;
    int totalExp = 0;
    for (var r in resumes) {
      totalSkills += r.skills.length;
      totalExp += r.experience.length;
    }
    double avgSkills = totalSkills / resumes.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildResumeMetric('Total Versions', resumes.length.toString(), Icons.copy_rounded, Colors.purple),
              _buildResumeMetric('Avg Skills', avgSkills.toStringAsFixed(1), Icons.psychology_rounded, Colors.teal),
              _buildResumeMetric('Experience', totalExp.toString(), Icons.history_edu_rounded, Colors.amber),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You have ${resumes.length} unique resume profiles ready for different job roles.',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textDark, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResumeMetric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: AppTheme.textGrey, fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildRecentItem(JobApplication app) {
    final statusColor = AppTheme.statusColor(app.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: statusColor.withValues(alpha: 0.1), child: Text(app.companyName[0], style: TextStyle(color: statusColor, fontWeight: FontWeight.bold))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(app.companyName, style: const TextStyle(fontWeight: FontWeight.w700)), Text(app.jobRole, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12))])),
          const Icon(Icons.chevron_right, color: AppTheme.textGrey, size: 20),
        ],
      ),
    );
  }
}
