import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

import '../models/certificate_recipient.dart';
import '../models/certificate_template.dart';
import '../models/editable_region.dart';

class CertificatePreview extends StatelessWidget {
  final CertificateTemplate template;
  final CertificateRecipient recipient;

  const CertificatePreview({
    super.key,
    required this.template,
    required this.recipient,
  });

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      child: Stack(
        children: [
          // Background Image
          Image.network(template.backgroundUrl),

          // Dynamic Text Overlays
          ...template.editableRegions.map((region) {
            return Positioned(
              left: region.bounds.left,
              top: region.bounds.top,
              child: SizedBox(
                width: region.bounds.width,
                height: region.bounds.height,
                child: _buildRegionContent(region),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRegionContent(EditableRegion region) {
    switch (region.type) {
      case 'text':
        return Text(
          _replacePlaceholders(region.defaultText),
          style: const TextStyle(fontSize: 16),
        );
      case 'date':
        return Text(DateFormat.yMMMMd().format(recipient.completionDate));
      default:
        return const SizedBox();
    }
  }

  String _replacePlaceholders(String text) {
    return text
        .replaceAll('[Name]', recipient.studentName)
        .replaceAll('[Course]', recipient.courseName)
        .replaceAll('[Score]', recipient.score?.toString() ?? '');
  }
}