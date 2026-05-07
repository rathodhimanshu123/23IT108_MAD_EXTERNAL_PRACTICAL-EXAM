import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/job_application_provider.dart';
import '../../models/job_application_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../applications/job_application_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatStatus(ApplicationStatus s) {
    String name = s.name;
    if (name == 'interviewScheduled') return 'Interview';
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobApplicationProvider>();
    final results = provider.filteredApplications;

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
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GlassContainer(
                      padding: EdgeInsets.zero,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: provider.setSearchQuery,
                        decoration: const InputDecoration(
                          hintText: 'Search company or role...',
                          prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // --- STEP 6: FILTER BY STATUS CHIPS ---
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _buildFilterChip(provider, null, 'All'),
                        ...ApplicationStatus.values.map((s) => _buildFilterChip(provider, s, _formatStatus(s))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: results.isEmpty 
                      ? const EmptyState(icon: Icons.search_off_rounded, title: 'No Results', subtitle: 'Try a different keyword or filter')
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: results.length,
                          itemBuilder: (context, index) => _buildResultItem(context, results[index]),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(JobApplicationProvider provider, ApplicationStatus? status, String label) {
    final isSelected = provider.statusFilter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : AppTheme.textGrey, fontWeight: FontWeight.w700)),
        onSelected: (val) => provider.setStatusFilter(status),
        selectedColor: AppTheme.primary,
        backgroundColor: AppTheme.inputBg,
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(Icons.search_rounded, color: Colors.white, size: 48),
        SizedBox(height: 8),
        Text('Quick Search', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
        Text('Filter by keyword or status', style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }

  Widget _buildResultItem(BuildContext context, JobApplication app) {
    final color = AppTheme.statusColor(app.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => JobApplicationScreen(application: app))),
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Text(app.companyName[0].toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold))),
        title: Text(app.companyName, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(app.jobRole, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textGrey),
      ),
    );
  }
}
