class TFormatException implements Exception {
  /// The error message associated with the exception.
  final String message;

  /// Constructor that takes an error message.
  TFormatException(this.message);

  /// Return the error message.
  String toString() => 'FormatException: $message';
}
