import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../assessment/controllers/assessment_controller.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';
import '../controller/announcement_controller.dart';
import '../widgets/announcement_card.dart';
import 'create_announcement_screen.dart';

class AnnouncementListScreen extends StatefulWidget {
  @override
  _AnnouncementListScreenState createState() => _AnnouncementListScreenState();
}

class _AnnouncementListScreenState extends State<AnnouncementListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final AnnouncementController controller;
  late final AssessmentController assessmentController;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AnnouncementController());
    assessmentController = Get.find<AssessmentController>();
    Get.find<AuthenticationRepository>().pauseRedirects();
  }

  @override
  void dispose() {
    Get.find<AuthenticationRepository>().resumeRedirects();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final isSmallScreen = MediaQuery.of(context).size.width < 400;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: TColors.white,
      drawer: isDesktop ? null : TeacherSidebar(user: assessmentController.appUser.value!),
      floatingActionButton: isSmallScreen ? FloatingActionButton(
        onPressed: () => Get.to(() => CreateAnnouncementScreen()),
        backgroundColor: TColors.primary,
        elevation: 4,
        mini: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
        ),
        child: const Icon(Icons.add, color: TColors.white, size: 20),
      ) : null,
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
                if (isDesktop) _buildDesktopAppBar(),
                if (!isDesktop) _buildMobileAppBar(isSmallScreen),
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                        child: CircularProgressIndicator(color: TColors.primary),
                      );
                    }

                    if (controller.announcements.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(isSmallScreen ? TSizes.sm : TSizes.defaultSpace),
                          child: Text(
                            'No announcements yet',
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 14 : 16,
                              color: TColors.darkGrey,
                            ),
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: TColors.primary,
                      onRefresh: () async => controller.fetchAnnouncements(),
                      child: ListView.builder(
                        padding: EdgeInsets.all(isSmallScreen ? TSizes.xs : TSizes.defaultSpace),
                        itemCount: controller.announcements.length,
                        itemBuilder: (context, index) {
                          final announcement = controller.announcements[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: isSmallScreen ? TSizes.xs : TSizes.sm,
                              left: isSmallScreen ? TSizes.xs : 0,
                              right: isSmallScreen ? TSizes.xs : 0,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: isSmallScreen
                                    ? MediaQuery.of(context).size.width - TSizes.xs * 2
                                    : double.infinity,
                              ),
                              child: AnnouncementCard(
                                announcement: announcement,
                                onDelete: () => _confirmDelete(announcement.id),
                                onEdit: () => Get.to(() => CreateAnnouncementScreen(announcement: announcement)),
                                isSmallScreen: isSmallScreen,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String announcementId) {
    Get.defaultDialog(
      title: 'Delete Announcement',
      middleText: 'Are you sure you want to delete this announcement?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: TColors.error,
      cancelTextColor: TColors.dark,
      onConfirm: () {
        controller.deleteAnnouncement(announcementId);
        Get.back();
      },
    );
  }

  Widget _buildDesktopAppBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: TColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace),
      child: Row(
        children: [
          Text(
            'Announcements',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: TColors.primary,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => Get.to(() => CreateAnnouncementScreen()),
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              foregroundColor: TColors.white,
              padding: EdgeInsets.symmetric(
                horizontal: TSizes.defaultSpace,
                vertical: TSizes.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
              ),
              elevation: 0,
            ),
            child: Text(
              'New Announcement',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileAppBar(bool isSmallScreen) {
    return AppBar(
      backgroundColor: TColors.white,
      elevation: 1,
      title: Text(
        'Announcements',
        style: GoogleFonts.poppins(
          fontSize: isSmallScreen ? 18 : 20,
          fontWeight: FontWeight.w600,
          color: TColors.primary,
        ),
      ),
      actions: [
        if (!isSmallScreen)
          Padding(
            padding: const EdgeInsets.only(right: TSizes.sm),
            child: ElevatedButton(
              onPressed: () => Get.to(() => CreateAnnouncementScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                foregroundColor: TColors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: TSizes.sm,
                  vertical: TSizes.xs,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
                ),
                elevation: 0,
              ),
              child: Text(
                'New',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}