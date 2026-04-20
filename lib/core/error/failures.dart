class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => 'AppFailure(message: $message)';
}

class ServiceFailure extends AppFailure {
  const ServiceFailure(super.message);
}
