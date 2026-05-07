import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/resume_model.dart';

class ResumeProvider extends ChangeNotifier {
  late Box<Resume> _resumeBox;
  bool _isLoading = false;
  String? _error;

  List<Resume> get resumes => _resumeBox.values.toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    _resumeBox = Hive.box<Resume>('resumes');
    notifyListeners();
  }

  Future<void> addResume(Resume resume) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _resumeBox.put(resume.id, resume);
      _error = null;
    } catch (e) {
      _error = 'Failed to add resume: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateResume(Resume resume) async {
    try {
      _isLoading = true;
      notifyListeners();
      final updated = resume.copyWith(updatedAt: DateTime.now());
      await _resumeBox.put(updated.id, updated);
      _error = null;
    } catch (e) {
      _error = 'Failed to update resume: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteResume(String id) async {
    try {
      await _resumeBox.delete(id);
      _error = null;
    } catch (e) {
      _error = 'Failed to delete resume: $e';
    }
    notifyListeners();
  }

  Resume? getResumeById(String id) {
    return _resumeBox.get(id);
  }

  String generateId() => const Uuid().v4();
}
