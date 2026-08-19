import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/analytics_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'dart:io' show File, Platform;
import 'dart:html' as html show AnchorElement, Blob, Url;
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xls;

import '../models/course_report.dart';

bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
bool get isDesktop =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

class ReportController extends GetxController {
  static ReportController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive variables
  final RxList<CourseReport> courseReports = <CourseReport>[].obs;
  final RxList<StudentPerformance> studentPerformance =
      <StudentPerformance>[].obs;
  final RxBool isLoading = false.obs;

  // Non-reactive
  String selectedReportType = 'course';
  String selectedCourseId = '';
  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  void onInit() {
    super.onInit();
    loadReports();
  }

  Future<void> loadReports() async {
    try {
      isLoading(true);
      courseReports.clear();
      studentPerformance.clear();

      final courseQuery = _firestore
          .collection('courseReports')
          .where('endDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(dateRange.start))
          .where('endDate',
          isLessThanOrEqualTo: Timestamp.fromDate(dateRange.end));

      final courseReportsSnapshot = await courseQuery.get();
      courseReports.assignAll(
        courseReportsSnapshot.docs.map((doc) => CourseReport.fromSnapshot(doc)),
      );

      if (selectedReportType == 'student' && selectedCourseId.isNotEmpty) {
        await _loadStudentPerformance(selectedCourseId);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load reports: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> _loadStudentPerformance(String courseId) async {
    try {
      final performanceSnapshot = await _firestore
          .collection('studentPerformance')
          .where('courseId', isEqualTo: courseId)
          .get();

      studentPerformance.assignAll(
        performanceSnapshot.docs
            .map((doc) => StudentPerformance.fromSnapshot(doc)),
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to load student performance: $e');
    }
  }

  void updateDateRange(DateTimeRange newRange) {
    dateRange = newRange;
    update();
    loadReports();
  }

  void setReportType(String type) {
    selectedReportType = type;
    update();
    loadReports();
  }

  void selectCourse(String courseId) {
    selectedCourseId = courseId;
    update();
    _loadStudentPerformance(courseId);
  }

  Future<void> exportReport(String format) async {
    try {
      isLoading(true);

      switch (format.toLowerCase()) {
        case 'csv':
          await _exportToCSV();
          break;
        case 'pdf':
          await _exportToPDF();
          break;
        case 'excel':
          await _exportToExcel();
          break;
        default:
          throw 'Unsupported export format: $format';
      }

      Get.snackbar('Success', 'Report exported as $format');
    } catch (e) {
      Get.snackbar('Error', 'Failed to export report: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading(false);
    }
  }

  // ---------------- CSV ----------------
  Future<void> _exportToCSV() async {
    final csvContent = StringBuffer();

    if (selectedReportType == 'course') {
      csvContent.writeln('Course,Enrollments,Completed,Completion %,Avg Score');
      for (final report in courseReports) {
        csvContent.writeln([
          '"${report.courseTitle}"',
          report.totalEnrollments,
          report.completedEnrollments,
          report.completionRate.toStringAsFixed(1),
          report.averageScore.toStringAsFixed(1),
        ].join(','));
      }
    } else {
      csvContent.writeln(
          'Student,Course,Quiz Score,Assignment Score,Total Score,Certificate');
      for (final performance in studentPerformance) {
        csvContent.writeln([
          '"${performance.studentName}"',
          '"${performance.courseTitle}"',
          performance.quizScore.toStringAsFixed(1),
          performance.assignmentScore.toStringAsFixed(1),
          performance.totalScore.toStringAsFixed(1),
          performance.certificateIssued ? 'Yes' : 'No',
        ].join(','));
      }
    }

    final bytes = Uint8List.fromList(csvContent.toString().codeUnits);
    final filename = 'report.csv';

    if (kIsWeb) {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/$filename';
      final file = File(path);
      await file.writeAsBytes(bytes);
      Get.snackbar('Saved', 'CSV saved at: $path');
    }
  }

  // ---------------- PDF ----------------
  Future<void> _exportToPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          if (selectedReportType == 'course') {
            return pw.Table.fromTextArray(
              headers: [
                'Course',
                'Enrollments',
                'Completed',
                'Completion %',
                'Avg Score'
              ],
              data: courseReports
                  .map((report) => [
                report.courseTitle,
                report.totalEnrollments.toString(),
                report.completedEnrollments.toString(),
                '${report.completionRate.toStringAsFixed(1)}%',
                report.averageScore.toStringAsFixed(1),
              ])
                  .toList(),
            );
          } else {
            return pw.Table.fromTextArray(
              headers: [
                'Student',
                'Course',
                'Quiz Score',
                'Assignment Score',
                'Total Score',
                'Certificate'
              ],
              data: studentPerformance
                  .map((performance) => [
                performance.studentName,
                performance.courseTitle,
                performance.quizScore.toStringAsFixed(1),
                performance.assignmentScore.toStringAsFixed(1),
                performance.totalScore.toStringAsFixed(1),
                performance.certificateIssued ? 'Yes' : 'No',
              ])
                  .toList(),
            );
          }
        },
      ),
    );

    final bytes = await pdf.save();
    const filename = 'report.pdf';

    if (kIsWeb) {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/$filename';
      final file = File(path);
      await file.writeAsBytes(bytes);
      Get.snackbar('Saved', 'PDF saved at: $path');
    }
  }

  // ---------------- Excel ----------------
  Future<void> _exportToExcel() async {
    final workbook = xls.Workbook();
    final sheet = workbook.worksheets[0];

    if (selectedReportType == 'course') {
      sheet.getRangeByIndex(1, 1).setText('Course');
      sheet.getRangeByIndex(1, 2).setText('Enrollments');
      sheet.getRangeByIndex(1, 3).setText('Completed');
      sheet.getRangeByIndex(1, 4).setText('Completion %');
      sheet.getRangeByIndex(1, 5).setText('Avg Score');

      for (int i = 0; i < courseReports.length; i++) {
        final report = courseReports[i];
        final row = i + 2;
        sheet.getRangeByIndex(row, 1).setText(report.courseTitle);
        sheet.getRangeByIndex(row, 2).setNumber(report.totalEnrollments.toDouble());
        sheet.getRangeByIndex(row, 3).setNumber(report.completedEnrollments.toDouble());
        sheet.getRangeByIndex(row, 4).setNumber(report.completionRate);
        sheet.getRangeByIndex(row, 5).setNumber(report.averageScore);
      }
    } else {
      sheet.getRangeByIndex(1, 1).setText('Student');
      sheet.getRangeByIndex(1, 2).setText('Course');
      sheet.getRangeByIndex(1, 3).setText('Quiz Score');
      sheet.getRangeByIndex(1, 4).setText('Assignment Score');
      sheet.getRangeByIndex(1, 5).setText('Total Score');
      sheet.getRangeByIndex(1, 6).setText('Certificate');

      for (int i = 0; i < studentPerformance.length; i++) {
        final performance = studentPerformance[i];
        final row = i + 2;
        sheet.getRangeByIndex(row, 1).setText(performance.studentName);
        sheet.getRangeByIndex(row, 2).setText(performance.courseTitle);
        sheet.getRangeByIndex(row, 3).setNumber(performance.quizScore);
        sheet.getRangeByIndex(row, 4).setNumber(performance.assignmentScore);
        sheet.getRangeByIndex(row, 5).setNumber(performance.totalScore);
        sheet
            .getRangeByIndex(row, 6)
            .setText(performance.certificateIssued ? 'Yes' : 'No');
      }
    }

    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();

    const filename = 'report.xlsx';

    if (kIsWeb) {
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/$filename';
      final file = File(path);
      await file.writeAsBytes(bytes, flush: true);
      Get.snackbar('Exported', 'Excel saved to: $path');
    }
  }
}
class StudentPerformance {
  final String studentId;
  final String studentName;
  final String courseId;
  final String courseTitle;
  final double quizScore;
  final double assignmentScore;
  final double totalScore;
  final DateTime completionDate;
  final bool certificateIssued;

  StudentPerformance({
    required this.studentId,
    required this.studentName,
    required this.courseId,
    required this.courseTitle,
    required this.quizScore,
    required this.assignmentScore,
    required this.totalScore,
    required this.completionDate,
    required this.certificateIssued,
  });

  factory StudentPerformance.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return StudentPerformance(
      studentId: snapshot.id,
      studentName: data['studentName'],
      courseId: data['courseId'],
      courseTitle: data['courseTitle'],
      quizScore: data['quizScore'].toDouble(),
      assignmentScore: data['assignmentScore'].toDouble(),
      totalScore: data['totalScore'].toDouble(),
      completionDate: (data['completionDate'] as Timestamp).toDate(),
      certificateIssued: data['certificateIssued'],
    );
  }
}