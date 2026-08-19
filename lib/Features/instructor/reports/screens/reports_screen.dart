// lib/features/instructor/reports/screens/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../course/controllers/course_controller.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';
import '../controllers/report_controller.dart';
import '../models/analytics_model.dart';
import '../models/course_report.dart';

class ReportsScreen extends StatelessWidget {
  final ReportController controller = Get.put(ReportController());
  final controller2 = Get.put(CourseController());
  ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop)
            SizedBox(
              width: 280,
              child: TeacherSidebar(user: controller2.appUser.value!),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  _buildReportTypeSelector(),
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  _buildDateRangePicker(),
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  Expanded(child: _buildReportContent()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Reports & Analytics',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: TColors.primary,
          ),
        ),
        GetBuilder<ReportController>(
          builder: (controller) {
            return DropdownButton<String>(
              value: controller.selectedReportType,
              items: ['course', 'student'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value == 'course' ? 'Course Reports' : 'Student Performance',
                    style: GoogleFonts.poppins(),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.selectedReportType;
                }
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildReportTypeSelector() {
    return Row(
      children: [
        _buildTypeButton('Course Analytics', 'course'),
        const SizedBox(width: TSizes.spaceBtwnItems),
        _buildTypeButton('Student Performance', 'student'),
      ],
    );
  }

  Widget _buildTypeButton(String text, String value) {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return ElevatedButton(
          onPressed: () => controller.selectedReportType,
          style: ElevatedButton.styleFrom(
            backgroundColor: controller.selectedReportType == value
                ? TColors.primary
                : TColors.light,
            foregroundColor: controller.selectedReportType == value
                ? TColors.white
                : TColors.dark,
          ),
          child: Text(text),
        );
      },
    );
  }

  Widget _buildDateRangePicker() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return InkWell(
          onTap: () async {
            final DateTimeRange? picked = await showDateRangePicker(
              context: Get.context!,
              initialDateRange: controller.dateRange,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(
                      primary: TColors.primary,
                      onPrimary: TColors.white,
                      surface: TColors.white,
                      onSurface: TColors.dark,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              controller.updateDateRange(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(TSizes.md),
            decoration: BoxDecoration(
              border: Border.all(color: TColors.grey),
              borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.calendar_today, size: 20),
                const SizedBox(width: TSizes.sm),
                Text(
                  '${DateFormat('MMM d, y').format(controller.dateRange.start)} '
                      '- ${DateFormat('MMM d, y').format(controller.dateRange.end)}',
                  style: GoogleFonts.poppins(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportContent() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              if (controller.selectedReportType == 'course') ...[
                SizedBox(
                  height: 300,
                  child: _buildCourseCharts(),
                ),
                const SizedBox(height: TSizes.spaceBtwnSections),
                _buildCourseReportTable(),
              ] else ...[
                SizedBox(
                  height: 300,
                  child: _buildStudentPerformanceCharts(),
                ),
                const SizedBox(height: TSizes.spaceBtwnSections),
                _buildStudentPerformanceTable(),
              ],
              const SizedBox(height: TSizes.spaceBtwnSections),
              _buildExportButtons(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCourseCharts() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return Row(
          children: [
            Expanded(
              child: SfCartesianChart(
                title: const ChartTitle(text: 'Enrollment Trends'),
                primaryXAxis: const CategoryAxis(),
                series: <CartesianSeries<CourseReport, String>>[
                  ColumnSeries<CourseReport, String>(
                    dataSource: controller.courseReports,
                    xValueMapper: (CourseReport report, _) => report.courseTitle,
                    yValueMapper: (CourseReport report, _) => report.totalEnrollments,
                    name: 'Enrollments',
                    color: TColors.primary,
                  )
                ],
              ),
            ),
            const SizedBox(width: TSizes.spaceBtwnItems),
            Expanded(
              child: SfCircularChart(
                title: const ChartTitle(text: 'Completion Rate'),
                series: <CircularSeries<CourseReport, String>>[
                  PieSeries<CourseReport, String>(
                    dataSource: controller.courseReports,
                    xValueMapper: (CourseReport report, _) => report.courseTitle,
                    yValueMapper: (CourseReport report, _) => report.completionRate,
                    dataLabelMapper: (CourseReport report, _) =>
                    '${report.completionRate.toStringAsFixed(1)}%',
                    dataLabelSettings: const DataLabelSettings(isVisible: true),
                  )
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCourseReportTable() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Enrollments')),
              DataColumn(label: Text('Completed')),
              DataColumn(label: Text('Completion %')),
              DataColumn(label: Text('Avg Score')),
            ],
            rows: controller.courseReports.map((report) {
              return DataRow(cells: [
                DataCell(Text(report.courseTitle)),
                DataCell(Text(report.totalEnrollments.toString())),
                DataCell(Text(report.completedEnrollments.toString())),
                DataCell(Text('${report.completionRate.toStringAsFixed(1)}%')),
                DataCell(Text(report.averageScore.toStringAsFixed(1))),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildStudentPerformanceCharts() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return SfCartesianChart(
          title: const ChartTitle(text: 'Student Performance'),
          primaryXAxis: const CategoryAxis(),
          series: <CartesianSeries<StudentPerformance, String>>[
            LineSeries<StudentPerformance, String>(
              dataSource: controller.studentPerformance,
              xValueMapper: (StudentPerformance sp, _) => sp.studentName,
              yValueMapper: (StudentPerformance sp, _) => sp.totalScore,
              name: 'Total Score',
              color: TColors.primary,
            ),
            LineSeries<StudentPerformance, String>(
              dataSource: controller.studentPerformance,
              xValueMapper: (StudentPerformance sp, _) => sp.studentName,
              yValueMapper: (StudentPerformance sp, _) => sp.quizScore,
              name: 'Quiz Score',
              color: TColors.primary2,
            ),
            LineSeries<StudentPerformance, String>(
              dataSource: controller.studentPerformance,
              xValueMapper: (StudentPerformance sp, _) => sp.studentName,
              yValueMapper: (StudentPerformance sp, _) => sp.assignmentScore,
              name: 'Assignment Score',
              color: TColors.info,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStudentPerformanceTable() {
    return GetBuilder<ReportController>(
      builder: (controller) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Student')),
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Quiz Score')),
              DataColumn(label: Text('Assignment Score')),
              DataColumn(label: Text('Total Score')),
              DataColumn(label: Text('Certificate')),
            ],
            rows: controller.studentPerformance.map((performance) {
              return DataRow(cells: [
                DataCell(Text(performance.studentName)),
                DataCell(Text(performance.courseTitle)),
                DataCell(Text(performance.quizScore.toStringAsFixed(1))),
                DataCell(Text(performance.assignmentScore.toStringAsFixed(1))),
                DataCell(Text(performance.totalScore.toStringAsFixed(1))),
                DataCell(Icon(
                  performance.certificateIssued ? Icons.check : Icons.close,
                  color: performance.certificateIssued ? Colors.green : Colors.red,
                )),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildExportButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildExportButton('CSV'),
        const SizedBox(width: TSizes.spaceBtwnItems),
        _buildExportButton('PDF'),
        const SizedBox(width: TSizes.spaceBtwnItems),
        _buildExportButton('Excel'),
      ],
    );
  }

  Widget _buildExportButton(String format) {
    return OutlinedButton(
      onPressed: () => controller.exportReport(format),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: TColors.primary),
      ),
      child: Text('Export as $format'),
    );
  }
}