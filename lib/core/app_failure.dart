enum FailureType {
  network,
  sessionExpired,
  validationOrRejected,
  serverError,
}

class AppFailure implements Exception {
  const AppFailure({
    required this.type,
    required this.message,
    this.statusCode,
  });

  final FailureType type;
  final String message;
  final int? statusCode;

  String get title {
    switch (type) {
      case FailureType.network:
        return 'Tidak Ada Jaringan / Server Tidak Terjangkau';
      case FailureType.sessionExpired:
        return 'Sesi Berakhir (401)';
      case FailureType.validationOrRejected:
        return 'Data Ditolak Server (${statusCode ?? 400})';
      case FailureType.serverError:
        return 'Gangguan Server (${statusCode ?? 500})';
    }
  }

  @override
  String toString() => '$title: $message';
}
