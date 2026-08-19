import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/announcement_model.dart';

class AnnouncementController extends GetxController {
  var announcements = <Announcement>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
  }

  void fetchAnnouncements() async {
    try {
      print('[AnnouncementController] Fetching announcements...');
      isLoading.value = true;

      final snapshot = await FirebaseFirestore.instance
          .collection('announcements')
      // .orderBy('createdAt', descending: true)
          .get();

      print('[AnnouncementController] Fetched ${snapshot.docs.length} documents');

      final fetchedAnnouncements = snapshot.docs.map((doc) {
        print('[AnnouncementController] Mapping doc ID: ${doc.id}, data: ${doc.data()}');
        return Announcement.fromMap(doc.id, doc.data());
      }).toList();

      announcements.assignAll(fetchedAnnouncements);
    } catch (e, stack) {
      print('[AnnouncementController] Error fetching announcements: $e');
      print(stack);
      Get.snackbar('Error', 'Failed to load announcements');
    } finally {
      isLoading.value = false;
    }
  }

  void createAnnouncement({
    required String title,
    required String content,
    required bool publishNow,
    DateTime? scheduledAt,
  }) async {
    try {
      final data = {
        'courseId': 'course_test',
        'title': title,
        'content': content,
        'createdAt': Timestamp.now(),
        'scheduledAt': scheduledAt != null ? Timestamp.fromDate(scheduledAt) : null,
        'isPublished': publishNow,
      };

      await FirebaseFirestore.instance.collection('announcements').add(data);
      fetchAnnouncements();
      Get.back();
    } catch (e) {
      print('[AnnouncementController] Error creating announcement: $e');
      Get.snackbar('Error', 'Failed to create announcement');
    }
  }

  void updateAnnouncement({
    required String id,
    required String title,
    required String content,
    required bool publishNow,
    DateTime? scheduledAt,
  }) async {
    try {
      final data = {
        'title': title,
        'content': content,
        'isPublished': publishNow,
        'scheduledAt': scheduledAt != null ? Timestamp.fromDate(scheduledAt) : null,
      };

      await FirebaseFirestore.instance.collection('announcements').doc(id).update(data);
      fetchAnnouncements();
      Get.snackbar('Success', 'Announcement updated successfully');
    } catch (e) {
      print('[AnnouncementController] Error updating announcement: $e');
      Get.snackbar('Error', 'Failed to update announcement');
    }
  }

  void deleteAnnouncement(String id) async {
    try {
      await FirebaseFirestore.instance.collection('announcements').doc(id).delete();
      fetchAnnouncements();
    } catch (e) {
      print('[AnnouncementController] Error deleting announcement: $e');
      Get.snackbar('Error', 'Failed to delete announcement');
    }
  }
}