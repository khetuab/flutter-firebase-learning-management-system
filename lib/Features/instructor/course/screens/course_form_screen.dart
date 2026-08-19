import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../models/course.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_controller.dart';

class CourseFormScreen extends StatefulWidget {
  final Course? course;
  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final controller = Get.find<CourseController>();
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  final _currentPage = 0.obs;

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final languageController = TextEditingController();
  final categoryController = TextEditingController();
  final enrollmentLimitController = TextEditingController();

  // Form values
  final hasCertificate = false.obs;
  final isPublic = true.obs;
  final status = 'DRAFT'.obs;
  final startDate = Rx<DateTime?>(null);
  final endDate = Rx<DateTime?>(null);

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _loadCourseData(widget.course!);
    } else {
      // Set default dates for new course
      startDate.value = DateTime.now();
      endDate.value = DateTime.now().add(const Duration(days: 30));
    }
  }

  void _loadCourseData(Course course) {
    titleController.text = course.title;
    descriptionController.text = course.description;
    priceController.text = course.price.toString();
    languageController.text = course.language;
    categoryController.text = course.category;
    enrollmentLimitController.text = course.enrollmentLimit.toString();
    hasCertificate.value = course.hasCertificate;
    isPublic.value = course.isPublic;
    status.value = course.status;
    startDate.value = course.startDate;
    endDate.value = course.endDate;
    controller.selectedThumbnail.value = course.thumbnailUrl;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    languageController.dispose();
    categoryController.dispose();
    enrollmentLimitController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null ? 'Create Course' : 'Edit Course'),
        backgroundColor: TColors.white,
        foregroundColor: TColors.primary,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Step Progress Indicator - Only this needs to be Obx
          Obx(() => _buildStepProgress()),
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => _currentPage.value = index,
                children: [
                  _buildBasicInfoPage(),
                  _buildSchedulePricingPage(),
                  _buildSettingsPage(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() => _buildBottomNavigation()),
    );
  }
  Widget _buildStepProgress() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: Colors.brown[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStepCircle(1, 'Basic Info'),
          _buildStepConnector(),
          _buildStepCircle(2, 'Schedule & Pricing'),
          _buildStepConnector(),
          _buildStepCircle(3, 'Settings'),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int stepNumber, String label) {
    final isActive = _currentPage.value >= stepNumber - 1;
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: isActive ? TColors.primary : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$stepNumber',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? TColors.primary : Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStepConnector() {
    return Expanded(
      child: Container(
        height: 2,
        color: Colors.grey[300],
        margin: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage.value > 0)
            OutlinedButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: TColors.primary),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Back',
                style: TextStyle(color: TColors.primary),
              ),
            ),
          if (_currentPage.value < 2)
            ElevatedButton(
              onPressed: _goToNextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Next',
                style: TextStyle(color: Colors.white),
              ),
            ),
          if (_currentPage.value == 2)
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                widget.course == null ? 'Create Course' : 'Update Course',
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Course Information',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: TColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Thumbnail
          // In _buildBasicInfoPage():
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Course Thumbnail',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: TColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: controller.pickThumbnail,
                child: Obx(() {
                  final thumbnail = controller.selectedThumbnail.value;
                  return Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.brown[100],
                      borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
                      border: Border.all(color: Colors.brown[300]!),
                      image: thumbnail != null
                          ? DecorationImage(
                        image: NetworkImage(thumbnail),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                    child: thumbnail == null
                        ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt,
                            size: 48, color: Colors.brown[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Add Course Thumbnail',
                          style: TextStyle(color: Colors.brown[600]),
                        ),
                      ],
                    )
                        : null,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Title
          TextFormField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Course Title',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          // Description
          TextFormField(
            controller: descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: TColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          // Category
          TextFormField(
            controller: categoryController,
            decoration: InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: TColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          // Language
          TextFormField(
            controller: languageController,
            decoration: InputDecoration(
              labelText: 'Language',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: TColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSchedulePricingPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schedule & Pricing',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: TColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Start Date
          _buildDateField(
            context,
            label: 'Start Date',
            date: startDate.value,
            onTap: () => _selectDate(context, isStartDate: true),
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          // End Date
          _buildDateField(
            context,
            label: 'End Date',
            date: endDate.value,
            onTap: () => _selectDate(context, isStartDate: false),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Price
          TextFormField(
            controller: priceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Price',
              prefixText: '\$ ',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: TColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Required';
              if (double.tryParse(value!) == null) return 'Invalid number';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(BuildContext context,
      {required String label, required DateTime? date, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: TColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? DateFormat.yMMMd().format(date)
                      : 'Select $label',
                  style: TextStyle(
                      color: date != null ? Colors.black : Colors.grey[600]),
                ),
                Icon(Icons.calendar_today, color: TColors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Course Settings',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: TColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: TColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() => DropdownButtonFormField<String>(
                value: status.value,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                items: ['DRAFT', 'PUBLISHED', 'ARCHIVED']
                    .map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => status.value = value!,
              )),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Visibility
          Obx(() => _buildSettingSwitch(
            context,
            title: 'Public Course',
            subtitle: 'Visible to all students',
            value: isPublic.value,
            onChanged: (value) => isPublic.value = value,
          )),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          // Certificate
          Obx(() => _buildSettingSwitch(
            context,
            title: 'Certificate Available',
            subtitle: 'Students will receive a certificate upon completion',
            value: hasCertificate.value,
            onChanged: (value) => hasCertificate.value = value,
          )),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Enrollment Limit
          TextFormField(
            controller: enrollmentLimitController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Enrollment Limit',
              hintText: '0 for unlimited',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8)),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: TColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a value (0 for unlimited)';
              }
              final num = int.tryParse(value);
              if (num == null) return 'Must be a number';
              if (num < 0) return 'Cannot be negative';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSwitch(BuildContext context,
      {required String title,
        required String subtitle,
        required bool value,
        required Function(bool) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.brown[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.brown[100]!),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: TColors.primary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        value: value,
        onChanged: onChanged,
        activeColor: TColors.primary,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context,
      {required bool isStartDate}) async {
    final initialDate = isStartDate
        ? startDate.value ?? DateTime.now()
        : endDate.value ?? DateTime.now().add(const Duration(days: 30));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: TColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (isStartDate) {
        startDate.value = pickedDate;
        // Ensure end date is after start date
        if (endDate.value != null && endDate.value!.isBefore(pickedDate)) {
          endDate.value = pickedDate.add(const Duration(days: 1));
        }
      } else {
        endDate.value = pickedDate;
      }
    }
  }

  void _goToNextPage() {
    // First validate the current page
    bool isValid = false;

    switch (_currentPage.value) {
      case 0:
        isValid = _validateBasicInfo();
        break;
      case 1:
        isValid = _validateSchedulePricing();
        break;
      case 2:
        isValid = _validateSettings();
        break;
    }

    // If validation failed, show error and return
    if (!isValid) {
      return;
    }

    // Handle navigation based on current page
    if (_currentPage.value < 2) {
      // For pages 0 and 1, go to next page
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ).then((_) {
        // Update current page index after animation completes
        _currentPage.value = _pageController.page?.round() ?? 0;
      });
    } else {
      // For last page (2), submit the form
      _submitForm();
    }
  }

  bool _validateBasicInfo() {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter course title',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter course description',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    if (controller.selectedThumbnail.value == null) {
      Get.snackbar('Required', 'Please select a thumbnail image',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    return true;
  }

  bool _validateSchedulePricing() {
    if (startDate.value == null) {
      Get.snackbar('Required', 'Please select start date',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    if (endDate.value == null) {
      Get.snackbar('Required', 'Please select end date',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    if (endDate.value!.isBefore(startDate.value!)) {
      Get.snackbar('Invalid', 'End date must be after start date',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    if (priceController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter course price',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    final price = double.tryParse(priceController.text);
    if (price == null || price < 0) {
      Get.snackbar('Invalid', 'Please enter a valid price',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    return true;
  }

  bool _validateSettings() {
    if (enrollmentLimitController.text.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter enrollment limit',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    final limit = int.tryParse(enrollmentLimitController.text);
    if (limit == null || limit < 0) {
      Get.snackbar('Invalid', 'Please enter valid enrollment limit (0 for unlimited)',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return false;
    }
    return true;
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (startDate.value == null || endDate.value == null) {
      Get.snackbar('Error', 'Please select start and end dates',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return;
    }
    if (endDate.value!.isBefore(startDate.value!)) {
      Get.snackbar('Error', 'End date must be after start date',
          backgroundColor: Colors.brown[100],
          colorText: TColors.primary);
      return;
    }

    final course = Course(
      id: widget.course?.id ?? '',
      title: titleController.text,
      description: descriptionController.text,
      instructorId: controller.appUser.value?.id ?? 'unknown',
      category: categoryController.text,
      language: languageController.text,
      thumbnailUrl: controller.selectedThumbnail.value ?? '',
      price: double.parse(priceController.text),
      status: status.value,
      hasCertificate: hasCertificate.value,
      isPublic: isPublic.value,
      enrollmentLimit: int.parse(enrollmentLimitController.text),
      totalEnrolled: widget.course?.totalEnrolled ?? 0,
      startDate: startDate.value!,
      endDate: endDate.value!,
      createdAt: widget.course?.createdAt ?? DateTime.now(),
      progress: widget.course!.progress,
    );

    if (widget.course == null) {
      controller.addCourse(course);
    } else {
      controller.updateCourse(course);
    }
  }
}