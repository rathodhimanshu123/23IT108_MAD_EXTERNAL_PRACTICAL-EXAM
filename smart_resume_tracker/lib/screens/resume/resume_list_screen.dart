import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/resume_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'resume_builder_screen.dart';

class ResumeListScreen extends StatelessWidget {
  const ResumeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final resumes = provider.resumes;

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
              child: resumes.isEmpty 
                ? const EmptyState(
                    icon: Icons.contact_page_rounded,
                    title: 'No Resumes Found',
                    subtitle: 'Create your first professional resume to start applying!',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(30),
                    itemCount: resumes.length,
                    itemBuilder: (context, index) => _buildResumeCard(context, resumes[index], provider),
                  ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumeBuilderScreen())),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(Icons.description_rounded, color: Colors.white, size: 48),
        SizedBox(height: 8),
        Text('My Resumes', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Manage your professional profiles', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }

  Widget _buildResumeCard(BuildContext context, Resume resume, ResumeProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: AppTheme.primary.withValues(alpha: 0.1), child: Text(resume.name[0], style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(resume.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(resume.profileTitle, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit_rounded, color: AppTheme.primary), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResumeBuilderScreen(resume: resume)))),
          IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent), onPressed: () => provider.deleteResume(resume.id)),
        ],
      ),
    );
  }
}
