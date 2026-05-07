import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/job_application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/job_application_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class JobApplicationScreen extends StatefulWidget {
  final JobApplication? application;

  const JobApplicationScreen({super.key, this.application});

  @override
  State<JobApplicationScreen> createState() => _JobApplicationScreenState();
}

class _JobApplicationScreenState extends State<JobApplicationScreen> {
  final _formKey = GlobalKey<FormState>(); // --- STEP 8: ADDED FOR VALIDATION ---
  final _companyCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();

  DateTime _dateApplied = DateTime.now();
  String? _selectedResumeId;
  String? _selectedResumeName;
  ApplicationStatus _status = ApplicationStatus.applied;

  @override
  void initState() {
    super.initState();
    if (widget.application != null) {
      final app = widget.application!;
      _companyCtrl.text = app.companyName;
      _roleCtrl.text = app.jobRole;
      _dateApplied = app.dateApplied;
      _selectedResumeId = app.resumeId;
      _selectedResumeName = app.resumeName;
      _status = app.status;
    }
  }

  String _formatStatus(ApplicationStatus s) {
    String name = s.name;
    if (name == 'interviewScheduled') return 'Interview Scheduled';
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final resumes = context.watch<ResumeProvider>().resumes;

    return Scaffold(
      backgroundColor: AppTheme.bgPurple,
      body: Column(
        children: [
          const SizedBox(height: 60),
          _buildHeader(),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Form(
                  key: _formKey, // --- STEP 8: ATTACHED FORM KEY ---
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Job Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 20),
                      _buildTextField(_companyCtrl, 'Company Name', Icons.business_rounded, required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_roleCtrl, 'Position / Role', Icons.work_rounded, required: true),
                      
                      const SizedBox(height: 32),
                      const Text('Resume & Date', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      _buildResumeSelector(resumes),
                      const SizedBox(height: 12),
                      _buildDatePicker(),

                      const SizedBox(height: 32),
                      const Text('Application Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: ApplicationStatus.values.map((s) {
                          final isSelected = _status == s;
                          final color = AppTheme.statusColor(s);
                          return GestureDetector(
                            onTap: () => setState(() => _status = s),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? color.withValues(alpha: 0.1) : AppTheme.inputBg,
                                borderRadius: BorderRadius.circular(15),
                                border: isSelected ? Border.all(color: color, width: 1.5) : null,
                              ),
                              child: Text(_formatStatus(s), style: TextStyle(color: isSelected ? color : AppTheme.textGrey, fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 48),
                      PremiumButton(
                        label: widget.application != null ? 'Update Application' : 'Add Application',
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Job Application', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              Text('Track your submission', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {bool required = false}) {
    return TextFormField(
      controller: ctrl,
      validator: (val) {
        if (required && (val == null || val.isEmpty)) return 'This field is required';
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        filled: true,
        fillColor: AppTheme.inputBg,
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildResumeSelector(List resumes) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(20)),
      child: DropdownButtonFormField<String>(
        value: _selectedResumeId,
        validator: (val) => val == null ? 'Please select a resume' : null,
        decoration: const InputDecoration(border: InputBorder.none, hintText: 'Select Resume Profile'),
        items: resumes.map<DropdownMenuItem<String>>((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
        onChanged: (val) {
          final resume = resumes.firstWhere((r) => r.id == val);
          setState(() { _selectedResumeId = val; _selectedResumeName = resume.name; });
        },
      ),
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(context: context, initialDate: _dateApplied, firstDate: DateTime(2020), lastDate: DateTime.now());
        if (picked != null) setState(() => _dateApplied = picked);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, color: AppTheme.primary, size: 20),
            const SizedBox(width: 12),
            Text(DateFormat('MMMM dd, yyyy').format(_dateApplied), style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textGrey),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) { // --- STEP 8: CHECK VALIDATION ---
      final provider = context.read<JobApplicationProvider>();
      final app = JobApplication(
        id: widget.application?.id ?? provider.generateUniqueId(),
        companyName: _companyCtrl.text,
        jobRole: _roleCtrl.text,
        dateApplied: _dateApplied,
        resumeId: _selectedResumeId ?? '',
        resumeName: _selectedResumeName ?? '',
        statusIndex: _status.index,
        createdAt: widget.application?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      if (widget.application != null) {
        provider.updateApplication(app);
      } else {
        provider.addApplication(app);
      }
      
      // --- STEP 8: SHOW FEEDBACK SNACKBAR ---
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Application saved successfully!'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      
      Navigator.pop(context);
    }
  }
}
