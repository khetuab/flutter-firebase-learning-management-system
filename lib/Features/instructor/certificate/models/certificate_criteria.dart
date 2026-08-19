class CertificateCriteria {
  bool autoGenerate;
  double minScoreRequired;
  String defaultMessage;
  bool includeInstructorSignature;

  CertificateCriteria({
    this.autoGenerate = true,
    this.minScoreRequired = 70.0,
    this.defaultMessage = 'This certifies that [Name] has successfully completed [Course].',
    this.includeInstructorSignature = true,
  });

  factory CertificateCriteria.fromJson(Map<String, dynamic> json) {
    return CertificateCriteria(
      autoGenerate: json['autoGenerate'],
      minScoreRequired: json['minScoreRequired'],
      defaultMessage: json['defaultMessage'],
      includeInstructorSignature: json['includeInstructorSignature'],
    );
  }

  Map<String, dynamic> toJson() => {
    'autoGenerate': autoGenerate,
    'minScoreRequired': minScoreRequired,
    'defaultMessage': defaultMessage,
    'includeInstructorSignature': includeInstructorSignature,
  };
}