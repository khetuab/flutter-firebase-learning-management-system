import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../models/deadline_model.dart';

class UpcomingDeadlineCard extends StatelessWidget {
  final Deadline deadline;

  const UpcomingDeadlineCard({super.key, required this.deadline});

  @override
  Widget build(BuildContext context) {
    final daysLeft = deadline.dueDate.difference(DateTime.now()).inDays;

    return Card(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.cardRadiusmd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Row(
          children: [
            // Deadline Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: TColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(TSizes.cardRadiussm),
              ),
              child: Center(
                child: Icon(
                  deadline.type == 'quiz' ? Icons.quiz : Icons.assignment,
                  color: TColors.primary,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: TSizes.spaceBtwnItems),

            // Deadline Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deadline.title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: TColors.primary,
                    ),
                  ),
                  Text(
                    deadline.courseTitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: TColors.darkerGrey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: TSizes.spaceBtwnItems),

            // Due Date
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: TSizes.sm,
                    vertical: TSizes.xs,
                  ),
                  decoration: BoxDecoration(
                    color: daysLeft <= 3 ? Colors.red.withOpacity(0.1) : TColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${daysLeft}d left',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: daysLeft <= 3 ? Colors.red : TColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwnItems / 2),
                Text(
                  DateFormat('MMM dd').format(deadline.dueDate),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: TColors.darkerGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}