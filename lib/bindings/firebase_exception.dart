class TFirebaseException implements Exception {
  /// The error code associated with the exception.
  final String code;

  /// Constructor that takes an error code.
  TFirebaseException(this.code);

  /// Get the corresponding error message based on the error code.
  String get message {
    switch (code) {
      case 'operation-not-allowed':
        return 'Operation not allowed. Please enable this service in the Firebase console.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'internal-error':
        return 'Internal server error. Please try again later.';
      case 'invalid-api-key':
        return 'Invalid API key. Please check your configuration.';
      default:
        return 'An unknown Firebase error occurred. Please try again.';
    }
  }
}
