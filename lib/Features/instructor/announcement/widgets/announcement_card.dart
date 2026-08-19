import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../models/announcement_model.dart';

class AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final bool isSmallScreen;

  const AnnouncementCard({
    super.key,
    required this.announcement,
    required this.onDelete,
    required this.onEdit,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.borderradiusmd),
      ),
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? TSizes.sm : TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with title and date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    announcement.title,
                    style: GoogleFonts.poppins(
                      fontSize: isSmallScreen ? 16 : 18,
                      fontWeight: FontWeight.w600,
                      color: TColors.primary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: isSmallScreen ? TSizes.xs : TSizes.sm),
                Text(
                  announcement.scheduledAt.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 10 : 12,
                    color: TColors.darkGrey,
                  ),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? TSizes.xs : TSizes.sm),

            // Status chip
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 8 : 12,
                vertical: isSmallScreen ? 2 : 4,
              ),
              decoration: BoxDecoration(
                color: announcement.isPublished
                    ? TColors.success.withOpacity(0.2)
                    : TColors.warning.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                announcement.isPublished ? 'Published' : 'Scheduled',
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 10 : 12,
                  fontWeight: FontWeight.w500,
                  color: announcement.isPublished ? TColors.success : TColors.warning,
                ),
              ),
            ),
            SizedBox(height: isSmallScreen ? TSizes.xs : TSizes.sm),

            // Content
            Text(
              announcement.content,
              style: GoogleFonts.poppins(
                fontSize: isSmallScreen ? 12 : 14,
                color: TColors.darkGrey,
              ),
            ),
            SizedBox(height: isSmallScreen ? TSizes.xs : TSizes.sm),

            // Footer with action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.edit,
                    size: isSmallScreen ? 18 : 24,
                    color: TColors.primary,
                  ),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: Icon(Icons.delete,
                    size: isSmallScreen ? 18 : 24,
                    color: TColors.error,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}