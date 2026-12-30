import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_account.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

/// Result returned from auth actions for clear UI error feedback.
class AuthResult {
  const AuthResult.ok()
      : success = true,
        errorMessage = null;
  const AuthResult.err(this.errorMessage) : success = false;

  final bool success;
  final String? errorMessage;
}

/// Manages user registration, login, password reset, guest session, and profile editing.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._db, this._storage);

  final DatabaseService _db;
  final StorageService _storage;

  UserAccount? _currentUser;
  bool _onboardingCompleted = false;
  bool _isInitialized = false;

  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isOnboardingCompleted => _onboardingCompleted;
  bool get isInitialized => _isInitialized;

  static String hashPassword(String password) {
    final bytes = utf8.encode('savevia_salt::$password');
    return sha256.convert(bytes).toString();
  }

  Future<void> loadSession() async {
    _onboardingCompleted = await _storage.loadOnboardingDone();
    final savedUserId = await _storage.loadCurrentUserId();
    if (savedUserId != null) {
      if (savedUserId == 'guest-user') {
        _currentUser = UserAccount(
          id: 'guest-user',
          fullName: 'Guest Citizen',
          email: 'guest@savevia.local',
          passwordHash: '',
          isGuest: true,
          createdAt: DateTime.now(),
        );
      } else {
        _currentUser = await _db.findUserById(savedUserId);
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    notifyListeners();
    await _storage.saveOnboardingDone(true);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    required String state,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final existing = await _db.findUserByEmail(cleanEmail);
    if (existing != null) {
      return const AuthResult.err('An account with this email already exists.');
    }

    final account = UserAccount(
      id: 'usr-${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: cleanEmail,
      passwordHash: hashPassword(password),
      state: state.trim().isEmpty ? 'Tamil Nadu' : state.trim(),
      createdAt: DateTime.now(),
    );

    await _db.upsertUser(account);
    _currentUser = account;
    await _storage.saveCurrentUserId(account.id);
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final account = await _db.findUserByEmail(cleanEmail);
    if (account == null) {
      return const AuthResult.err('No account found for this email.');
    }
    if (account.passwordHash != hashPassword(password)) {
      return const AuthResult.err('Incorrect password. Please try again.');
    }

    _currentUser = account;
    await _storage.saveCurrentUserId(account.id);
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final account = await _db.findUserByEmail(cleanEmail);
    if (account == null) {
      return const AuthResult.err('Email address is not registered.');
    }

    final updated = account.copyWith(passwordHash: hashPassword(newPassword));
    await _db.upsertUser(updated);
    return const AuthResult.ok();
  }

  Future<void> loginAsGuest() async {
    final guest = UserAccount(
      id: 'guest-user',
      fullName: 'Guest Citizen',
      email: 'guest@savevia.local',
      passwordHash: '',
      isGuest: true,
      createdAt: DateTime.now(),
    );
    _currentUser = guest;
    await _storage.saveCurrentUserId(guest.id);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    required String state,
    required String occupation,
    required int age,
  }) async {
    final current = _currentUser;
    if (current == null) return;
    final updated = current.copyWith(
      fullName: fullName.trim().isEmpty ? current.fullName : fullName.trim(),
      state: state,
      occupation: occupation,
      age: age,
    );
    _currentUser = updated;
    if (!updated.isGuest) {
      await _db.upsertUser(updated);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.saveCurrentUserId(null);
    notifyListeners();
  }
}
