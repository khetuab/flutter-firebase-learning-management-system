import 'package:flutter/material.dart';

import '../controllers/template_controller.dart';
import '../models/certificate_criteria.dart';

class SettingsForm extends StatefulWidget {
  final CertificateCriteria criteria;
  final ValueChanged<CertificateCriteria> onChanged;

  const SettingsForm({
    super.key,
    required this.criteria,
    required this.onChanged,
  });

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  late final TextEditingController _messageController;
  late final TextEditingController _minScoreController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.criteria.defaultMessage);
    _minScoreController = TextEditingController(
      text: widget.criteria.minScoreRequired.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _minScoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Certificate Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),

          // Auto-Generate Toggle
          SwitchListTile(
            title: const Text('Auto-generate certificates'),
            subtitle: const Text('Generate when students complete course'),
            value: widget.criteria.autoGenerate,
            onChanged: (value) => _updateCriteria(widget.criteria.copyWith(autoGenerate: value)),
          ),

          // Minimum Score
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _minScoreController,
              decoration: const InputDecoration(
                labelText: 'Minimum Score (%)',
                border: OutlineInputBorder(),
                suffixText: '%',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final score = double.tryParse(value) ?? 0;
                _updateCriteria(widget.criteria.copyWith(minScoreRequired: score));
              },
            ),
          ),

          const SizedBox(height: 16),

          // Custom Message
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Certificate Text',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
                hintText: 'This certifies that [Name]...',
              ),
              maxLines: 3,
              onChanged: (value) => _updateCriteria(widget.criteria.copyWith(defaultMessage: value)),
            ),
          ),

          const SizedBox(height: 16),

          // Signature Toggle
          SwitchListTile(
            title: const Text('Include instructor signature'),
            value: widget.criteria.includeInstructorSignature,
            onChanged: (value) => _updateCriteria(
              widget.criteria.copyWith(includeInstructorSignature: value),
            ),
          ),

          // Placeholder Guide
          ExpansionTile(
            title: const Text('Available placeholders'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPlaceholderItem('[Name]', 'Student name'),
                    _buildPlaceholderItem('[Course]', 'Course title'),
                    _buildPlaceholderItem('[Score]', 'Completion score'),
                    _buildPlaceholderItem('[Date]', 'Completion date'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderItem(String placeholder, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(placeholder),
          ),
          const SizedBox(width: 8),
          Text(description, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _updateCriteria(CertificateCriteria newCriteria) {
    widget.onChanged(newCriteria);
  }
}

// Extension for easy copying
extension CertificateCriteriaCopyWith on CertificateCriteria {
  CertificateCriteria copyWith({
    bool? autoGenerate,
    double? minScoreRequired,
    String? defaultMessage,
    bool? includeInstructorSignature,
  }) {
    return CertificateCriteria(
      autoGenerate: autoGenerate ?? this.autoGenerate,
      minScoreRequired: minScoreRequired ?? this.minScoreRequired,
      defaultMessage: defaultMessage ?? this.defaultMessage,
      includeInstructorSignature: includeInstructorSignature ?? this.includeInstructorSignature,
    );
  }
}