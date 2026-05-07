import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/resume_model.dart';
import 'models/job_application_model.dart';
import 'providers/resume_provider.dart';
import 'providers/job_application_provider.dart';
import 'theme/app_theme.dart';
import 'navigation/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light),
  );

  await Hive.initFlutter();
  Hive.registerAdapter(EducationAdapter());
  Hive.registerAdapter(ExperienceAdapter());
  Hive.registerAdapter(ResumeAdapter());
  Hive.registerAdapter(JobApplicationAdapter());

  await Hive.openBox<Resume>('resumes');
  await Hive.openBox<JobApplication>('job_applications');

  runApp(const SmartResumeTrackerApp());
}

class SmartResumeTrackerApp extends StatelessWidget {
  const SmartResumeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ResumeProvider()..init()),
        ChangeNotifierProvider(create: (_) => JobApplicationProvider()..init()),
      ],
      child: MaterialApp(
        title: 'Smart Resume Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavigation()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.description_rounded, color: Colors.white, size: 80),
            ),
            const SizedBox(height: 24),
            const Text(
              'Smart Resume Tracker',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const Text(
              'Your Career, Organized',
              style: TextStyle(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
