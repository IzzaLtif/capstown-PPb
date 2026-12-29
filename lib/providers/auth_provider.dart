import 'package:flutter/foundation.dart';

import '../core/app_failure.dart';
import '../models/user_session.dart';
import '../services/local_storage_service.dart';
import '../services/rest_api_service.dart';
import '../services/secure_token_storage.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required RestApiService apiService,
    required SecureTokenStorage tokenStorage,
    required LocalStorageService localStorage,
  })  : _apiService = apiService,
        _tokenStorage = tokenStorage,
        _localStorage = localStorage;

  final RestApiService _apiService;
  final SecureTokenStorage _tokenStorage;
  final LocalStorageService _localStorage;

  UserSession? _session;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  AppFailure? _authFailure;

  UserSession? get session => _session;
  bool get isAuthenticated => _session != null && _session!.token.isNotEmpty;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  AppFailure? get authFailure => _authFailure;
  String get apiBaseUrl => _apiService.baseUrl;

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();

    final savedUrl = await _localStorage.loadApiBaseUrl();
    _apiService.setBaseUrl(savedUrl);
    _session = await _tokenStorage.readSession();

    _isInitializing = false;
    notifyListeners();
  }

  Future<void> updateApiBaseUrl(String newUrl) async {
    final cleaned = newUrl.trim();
    if (cleaned.isEmpty) return;
    _apiService.setBaseUrl(cleaned);
    await _localStorage.saveApiBaseUrl(cleaned);
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _authFailure = null;
    notifyListeners();

    try {
      final session = await _apiService.login(
        email: email,
        password: password,
      );
      await _tokenStorage.saveSession(session);
      _session = session;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on AppFailure catch (failure) {
      _authFailure = failure;
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String businessName,
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _authFailure = null;
    notifyListeners();

    try {
      final session = await _apiService.register(
        businessName: businessName,
        email: email,
        password: password,
      );
      await _tokenStorage.saveSession(session);
      _session = session;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on AppFailure catch (failure) {
      _authFailure = failure;
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> corruptTokenForTesting() async {
    if (_session == null) return;
    final corrupted = UserSession(
      token: 'corrupted_invalid_token_g2',
      userId: _session!.userId,
      businessName: _session!.businessName,
      email: _session!.email,
    );
    await _tokenStorage.saveSession(corrupted);
    _session = corrupted;
    notifyListeners();
  }

  Future<void> logout({AppFailure? reason}) async {
    await _tokenStorage.clearSession();
    await _localStorage.clearUserOrdersAndQueue();
    _session = null;
    _authFailure = reason;
    notifyListeners();
  }

  void clearAuthFailure() {
    _authFailure = null;
    notifyListeners();
  }
}
