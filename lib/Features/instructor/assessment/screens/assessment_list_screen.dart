import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../models/assignment.dart';
import '../../../../models/quiz.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../controllers/assessment_controller.dart';
import '../widgets/assessment_card.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';

class AssessmentListScreen extends StatefulWidget {
  const AssessmentListScreen({super.key});

  @override
  State<AssessmentListScreen> createState() => _AssessmentListScreenState();
}
class _AssessmentListScreenState extends State<AssessmentListScreen> {
  final AssessmentController assessmentController = Get.find();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final authRepo = Get.find<AuthenticationRepository>();
  bool _isLoading = true;
  String? _currentUserId;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterType = 'All';
  List<dynamic> _allAssessments = [];

  @override
  void initState() {
    super.initState();
    print('[AssessmentListScreen] Initializing screen');
    _initializeUser();
  }

  @override
  void dispose() {
    authRepo.resumeRedirects(); // Resume when screen disposes
    super.dispose();
  }

  Future<void> _initializeUser() async {
    try {
      print('[AssessmentListScreen] Initializing user data');

      // Wait for controller to initialize
      if (assessmentController.appUser.value == null) {
        print('[AssessmentListScreen] Waiting for user data to load...');
        await Future.delayed(const Duration(seconds: 1));

        if (assessmentController.appUser.value == null) {
          throw 'User data not loaded after waiting';
        }
      }

      setState(() {
        _currentUserId = assessmentController.appUser.value!.id;
        _isLoading = false;
        _errorMessage = null;
      });
      print('[AssessmentListScreen] User initialized with ID: $_currentUserId');

      // Only after everything is loaded, allow redirects
      authRepo.resumeRedirects();

    } catch (e, stackTrace) {
      print('[AssessmentListScreen] Error initializing user: $e');
      print(stackTrace);
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _retryInitialization() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    print('[AssessmentListScreen] Retrying initialization...');
    await _initializeUser();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    if (_isLoading) {
      print('[AssessmentListScreen] Building loading state');
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: TColors.primary),
              SizedBox(height: TSizes.spaceBtwnItems),
              Text('Loading user data...', style: GoogleFonts.poppins()),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null || _currentUserId == null) {
      print('[AssessmentListScreen] Building error state: $_errorMessage');
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: TColors.error, size: 48),
              SizedBox(height: TSizes.spaceBtwnItems),
              Text(
                'Failed to load user data',
                style: GoogleFonts.poppins(fontSize: 18),
              ),
              SizedBox(height: TSizes.spaceBtwnItems),
              Text(
                _errorMessage ?? 'Unknown error occurred',
                style: GoogleFonts.poppins(color: TColors.darkGrey),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: TSizes.spaceBtwnSections),
              ElevatedButton(
                onPressed: _retryInitialization,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: TSizes.defaultSpace,
                    vertical: TSizes.sm,
                  ),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(color: TColors.white),
                ),
              ),
              SizedBox(height: TSizes.sm),
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'Go Back',
                  style: GoogleFonts.poppins(color: TColors.primary),
                ),
              ),
            ],
          ),
        ),
      );
    }

    print('[AssessmentListScreen] Building main content');
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : TeacherSidebar(user: assessmentController.appUser.value!),
      body: Row(
        children: [
          if (isDesktop)
            SizedBox(
              width: 280,
              child: TeacherSidebar(user: assessmentController.appUser.value!),
            ),
          Expanded(
            child: Column(
              children: [
                if (isDesktop) _buildDesktopAppBar(isDark),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(
                        isDesktop ? TSizes.defaultSpace : TSizes.sm),
                    child: _buildAssessmentList(isDesktop),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

    );
  }


  Widget _buildDesktopAppBar(bool isDark) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: TColors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? TColors.darkGrey : TColors.grey,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: TSizes.defaultSpace,
      ),
      child: Row(
        children: [
          Text(
            'Assessments',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: TColors.primary,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildAssessmentList(bool isDesktop) {
    return FutureBuilder<List<dynamic>>(
      future: assessmentController.getAssessments(_currentUserId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: TColors.primary));
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error loading assessments',
                    style: GoogleFonts.poppins(color: TColors.error)),
                SizedBox(height: TSizes.spaceBtwnItems),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'No assessments found',
              style: GoogleFonts.poppins(),
            ),
          );
        }

        // Store all assessments when first loaded
        if (_allAssessments.isEmpty) {
          _allAssessments = snapshot.data!;
        }

        // Filter assessments based on search and type
        final filteredAssessments = _filterAssessments(_allAssessments);

        return Column(
          children: [
            _buildFilterRow(isDesktop),
            SizedBox(height: TSizes.spaceBtwnItems),
            Expanded(
              child: filteredAssessments.isEmpty
                  ? Center(
                child: Text(
                  'No matching assessments found',
                  style: GoogleFonts.poppins(),
                ),
              )
                  : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: filteredAssessments.length,
                itemBuilder: (_, index) {
                  final assessment = filteredAssessments[index];
                  return AssessmentCard(
                    assessment: assessment,
                    isQuiz: assessment is Quiz,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  List<dynamic> _filterAssessments(List<dynamic> assessments) {
    return assessments.where((assessment) {
      // Filter by type
      final typeMatches = _filterType == 'All' ||
          (_filterType == 'Assignments' && assessment is Assignment) ||
          (_filterType == 'Quizzes' && assessment is Quiz);

      // Filter by search query
      final searchMatches = assessment.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      return typeMatches && searchMatches;
    }).toList();
  }
  void _handleFabPress() {
    // Implement your FAB action
    Get.snackbar('Action', 'FAB pressed');
  }

  Widget _buildFilterRow(bool isDesktop) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search assessments...',
              prefixIcon: Icon(Icons.search, color: TColors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: isDesktop ? TSizes.md : TSizes.sm,
                horizontal: TSizes.md,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        if (isDesktop) SizedBox(width: TSizes.spaceBtwnItems),
        if (isDesktop)
          Container(
            padding: EdgeInsets.symmetric(horizontal: TSizes.sm),
            decoration: BoxDecoration(
              border: Border.all(color: TColors.grey),
              borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _filterType,
                items: ['All', 'Assignments', 'Quizzes']
                    .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: GoogleFonts.poppins()),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _filterType = value!;
                  });
                },
              ),
            ),
          ),
      ],
    );
  }
}