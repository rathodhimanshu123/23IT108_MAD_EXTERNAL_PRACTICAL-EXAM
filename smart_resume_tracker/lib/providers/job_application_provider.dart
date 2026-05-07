import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/job_application_model.dart';

class JobApplicationProvider extends ChangeNotifier {
  late Box<JobApplication> _appBox;
  bool _isLoading = false;
  String? _error;

  // Filter state
  String _searchQuery = '';
  ApplicationStatus? _statusFilter;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  List<JobApplication> get allApplications => _appBox.values.toList()
    ..sort((a, b) => b.dateApplied.compareTo(a.dateApplied));

  List<JobApplication> get filteredApplications {
    return allApplications.where((app) {
      final matchesSearch = _searchQuery.isEmpty ||
          app.companyName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.jobRole.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus =
          _statusFilter == null || app.status == _statusFilter;
      final matchesFrom =
          _dateFrom == null || app.dateApplied.isAfter(_dateFrom!);
      final matchesTo = _dateTo == null ||
          app.dateApplied.isBefore(_dateTo!.add(const Duration(days: 1)));
      return matchesSearch && matchesStatus && matchesFrom && matchesTo;
    }).toList();
  }

  List<JobApplication> get recentApplications =>
      allApplications.take(5).toList();

  int get totalApplications => allApplications.length;

  Map<ApplicationStatus, int> get statusDistribution {
    final map = <ApplicationStatus, int>{};
    for (final status in ApplicationStatus.values) {
      map[status] =
          allApplications.where((app) => app.status == status).length;
    }
    return map;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  ApplicationStatus? get statusFilter => _statusFilter;
  DateTime? get dateFrom => _dateFrom;
  DateTime? get dateTo => _dateTo;

  Future<void> init() async {
    _appBox = Hive.box<JobApplication>('job_applications');
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(ApplicationStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    _dateFrom = from;
    _dateTo = to;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _dateFrom = null;
    _dateTo = null;
    notifyListeners();
  }

  Future<bool> addApplication(JobApplication application) async {
    // Check for potential duplicates
    final duplicate = allApplications.any((app) =>
        app.companyName.toLowerCase() ==
            application.companyName.toLowerCase() &&
        app.jobRole.toLowerCase() == application.jobRole.toLowerCase() &&
        app.dateApplied.year == application.dateApplied.year &&
        app.dateApplied.month == application.dateApplied.month);
    if (duplicate) return false;

    try {
      _isLoading = true;
      notifyListeners();
      await _appBox.put(application.id, application);
      _error = null;
    } catch (e) {
      _error = 'Failed to add application: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return true;
  }

  Future<void> updateStatus(String id, ApplicationStatus status) async {
    final app = _appBox.get(id);
    if (app != null) {
      app.statusIndex = status.index;
      app.updatedAt = DateTime.now();
      await app.save();
      notifyListeners();
    }
  }

  Future<void> updateApplication(JobApplication application) async {
    try {
      _isLoading = true;
      notifyListeners();
      final updated = application.copyWith(updatedAt: DateTime.now());
      await _appBox.put(updated.id, updated);
      _error = null;
    } catch (e) {
      _error = 'Failed to update application: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteApplication(String id) async {
    try {
      await _appBox.delete(id);
      _error = null;
    } catch (e) {
      _error = 'Failed to delete application: $e';
    }
    notifyListeners();
  }

  String generateApplicationId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    return 'APP-$timestamp';
  }

  String generateUniqueId() => const Uuid().v4();
}
