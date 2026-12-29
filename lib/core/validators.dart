class AppValidators {
  static String? validateBusinessName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Nama bisnis wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Nama bisnis minimal 3 karakter.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (raw.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    return null;
  }

  static String? validateRecipient(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Nama bisnis atau penerima wajib diisi.';
    }
    if (trimmed.length < 3) {
      return 'Minimal 3 karakter.';
    }
    if (!RegExp(r'[a-zA-Z0-9]').hasMatch(trimmed)) {
      return 'Masukkan nama bisnis atau penerima yang valid.';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Alamat pengiriman wajib diisi.';
    }
    if (trimmed.length < 10) {
      return 'Alamat terlalu singkat (minimal 10 karakter).';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(trimmed)) {
      return 'Masukkan alamat pengiriman yang jelas.';
    }
    return null;
  }
}
