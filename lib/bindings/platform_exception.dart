class TPlatformException implements Exception {
  /// The error code associated with the exception.


  /// The error message associated with the exception.
  final String message;

  /// The details associated with the exception.
  final dynamic details;

  /// Constructor that takes an error code, message, and optional details.
  TPlatformException(String code, {
    required this.message,
    this.details,
  });

  @override
  String toString() {
    return 'PlatformException( $message, $details)';
  }
}
