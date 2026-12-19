class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => code == null ? message : '[$code] $message';
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

class FirebaseNotConfiguredException extends AppException {
  const FirebaseNotConfiguredException([
    super.message =
        'Firebase is not yet configured for this environment. Run `flutterfire configure` or start the Firebase Emulator Suite.',
  ]) : super(code: 'firebase-not-configured');
}
