import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/resume_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class ResumeBuilderScreen extends StatefulWidget {
  final Resume? resume;

  const ResumeBuilderScreen({super.key, this.resume});

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Personal info controllers
  final _nameCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();

  final List<String> _skills = [];
  final _skillCtrl = TextEditingController();
  final List<Education> _education = [];
  final List<Experience> _experience = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (widget.resume != null) {
      _loadResume(widget.resume!);
    }
  }

  void _loadResume(Resume r) {
    _nameCtrl.text = r.name;
    _titleCtrl.text = r.profileTitle;
    _emailCtrl.text = r.email;
    _summaryCtrl.text = r.summary;
    _skills.addAll(r.skills);
    _education.addAll(r.education);
    _experience.addAll(r.experience);
  }

  Future<void> _saveResume() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _tabController.animateTo(0);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name is required')));
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<ResumeProvider>();
    final now = DateTime.now();

    final resume = Resume(
      id: widget.resume?.id ?? provider.generateId(),
      name: _nameCtrl.text.trim(),
      profileTitle: _titleCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: widget.resume?.phone ?? '',
      address: widget.resume?.address ?? '',
      summary: _summaryCtrl.text.trim(),
      skills: List.from(_skills),
      education: List.from(_education),
      experience: List.from(_experience),
      createdAt: widget.resume?.createdAt ?? now,
      updatedAt: now,
    );

    if (widget.resume != null) await provider.updateResume(resume);
    else await provider.addResume(resume);

    setState(() => _isSaving = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  TabBar(
                    controller: _tabController,
                    indicatorColor: AppTheme.primary,
                    labelColor: AppTheme.primary,
                    unselectedLabelColor: AppTheme.textGrey,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    tabs: const [
                      Tab(text: 'Personal'),
                      Tab(text: 'Edu'),
                      Tab(text: 'Skills'),
                      Tab(text: 'Exp'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildPersonalTab(),
                        _buildEducationTab(),
                        _buildSkillsTab(),
                        _buildExperienceTab(),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
                    child: PremiumButton(
                      label: _isSaving ? 'Processing...' : 'Save Profile',
                      onPressed: _saveResume,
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.resume != null ? 'Edit Resume' : 'Create Resume',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const Text('Build your career profile', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildTextField(_nameCtrl, 'Full Name', Icons.person_rounded),
          const SizedBox(height: 16),
          _buildTextField(_titleCtrl, 'Professional Title', Icons.work_rounded),
          const SizedBox(height: 16),
          _buildTextField(_emailCtrl, 'Work Email', Icons.email_rounded),
          const SizedBox(height: 16),
          _buildTextField(_summaryCtrl, 'Professional Summary', Icons.notes_rounded, maxLines: 5),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
        filled: true,
        fillColor: AppTheme.inputBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildEducationTab() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PremiumButton(label: '+ Add Education', onPressed: () => _addEducation(), isPrimary: false),
        const SizedBox(height: 20),
        ..._education.map((e) => _buildItemCard(e.institution, e.degree, () { setState(() => _education.remove(e)); })),
      ],
    );
  }

  Widget _buildSkillsTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildTextField(_skillCtrl, 'Enter Skill (e.g. Flutter)', Icons.psychology_rounded),
          const SizedBox(height: 12),
          PremiumButton(label: 'Add Skill', onPressed: () {
            if (_skillCtrl.text.isNotEmpty) { setState(() => _skills.add(_skillCtrl.text)); _skillCtrl.clear(); }
          }, isPrimary: false),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _skills.map((s) => Chip(
              label: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              backgroundColor: AppTheme.inputBg,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              onDeleted: () { setState(() => _skills.remove(s)); },
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceTab() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PremiumButton(label: '+ Add Experience', onPressed: () => _addExperience(), isPrimary: false),
        const SizedBox(height: 20),
        ..._experience.map((e) => _buildItemCard(e.company, e.role, () { setState(() => _experience.remove(e)); })),
      ],
    );
  }

  Widget _buildItemCard(String title, String subtitle, VoidCallback onDelete) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(subtitle, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
          ])),
          IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 20), onPressed: onDelete),
        ],
      ),
    );
  }

  void _addEducation() {
    final inst = TextEditingController();
    final deg = TextEditingController();
    showModalBottomSheet(context: context, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))), builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Add Education', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        _buildTextField(inst, 'Institution', Icons.business_rounded),
        const SizedBox(height: 12),
        _buildTextField(deg, 'Degree / Course', Icons.school_rounded),
        const SizedBox(height: 24),
        PremiumButton(label: 'Add', onPressed: () {
          if (inst.text.isNotEmpty) { setState(() => _education.add(Education(institution: inst.text, degree: deg.text, year: '', grade: ''))); Navigator.pop(ctx); }
        }),
      ]),
    ));
  }

  void _addExperience() {
    final comp = TextEditingController();
    final role = TextEditingController();
    showModalBottomSheet(context: context, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))), builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Add Experience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        _buildTextField(comp, 'Company Name', Icons.business_rounded),
        const SizedBox(height: 12),
        _buildTextField(role, 'Your Role', Icons.work_rounded),
        const SizedBox(height: 24),
        PremiumButton(label: 'Add', onPressed: () {
          if (comp.text.isNotEmpty) { setState(() => _experience.add(Experience(company: comp.text, role: role.text, duration: '', description: ''))); Navigator.pop(ctx); }
        }),
      ]),
    ));
  }
}
