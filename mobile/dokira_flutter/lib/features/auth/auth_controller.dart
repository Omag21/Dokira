import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/session_storage.dart';

enum UserRole { patient, medecin, admin }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.patient:
        return 'Patient';
      case UserRole.medecin:
        return 'Médecin';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get storageValue => name;

  static UserRole? fromStorage(String? value) {
    if (value == null) return null;
    for (final role in UserRole.values) {
      if (role.name == value) {
        return role;
      }
    }
    return null;
  }
}

class AuthController extends ChangeNotifier {
  final ApiClient _api = ApiClient.instance;
  final SessionStorage _storage = SessionStorage();

  bool isLoading = false;
  bool isRestoringSession = true;
  bool isAuthenticated = false;
  UserRole? role;
  Map<String, dynamic>? me;
  String? error;

  Future<void> restoreSession() async {
    isRestoringSession = true;
    notifyListeners();

    role = UserRoleX.fromStorage(await _storage.getRole());
    isAuthenticated = role != null;

    if (isAuthenticated) {
      await refreshMe();
    }

    isRestoringSession = false;
    notifyListeners();
  }

  Future<bool> login({
    required UserRole role,
    required String email,
    required String password,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final path = switch (role) {
      UserRole.patient => '/connexion',
      UserRole.medecin => '/medecin/connexion',
      UserRole.admin => '/admin/connexion',
    };

    final res = await _api.postForm(path, body: {
      'email': email,
      'password': password,
    });

    if (res.ok) {
      this.role = role;
      isAuthenticated = true;
      await _storage.saveRole(role.storageValue);
      await refreshMe();
      isLoading = false;
      notifyListeners();
      return true;
    }

    error = res.message ?? 'Échec de connexion';
    isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register({
    required UserRole role,
    required Map<String, dynamic> payload,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    final path = switch (role) {
      UserRole.patient => '/inscription',
      UserRole.medecin => '/medecin/inscription',
      UserRole.admin => '/admin/inscription',
    };

    final res = await _api.postForm(path, body: payload);

    if (!res.ok) {
      error = res.message ?? 'Échec inscription';
      isLoading = false;
      notifyListeners();
      return false;
    }

    isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> refreshMe() async {
    if (role == null) return;

    final path = switch (role!) {
      UserRole.patient => '/api/patient/info',
      UserRole.medecin => '/medecin/api/info',
      UserRole.admin => '/admin/api/profil',
    };

    final res = await _api.get(path);
    if (res.ok && res.data is Map<String, dynamic>) {
      me = res.data as Map<String, dynamic>;
    }
  }

  Future<void> logout() async {
    if (role != null) {
      final path = switch (role!) {
        UserRole.patient => '/deconnexion',
        UserRole.medecin => '/medecin/deconnexionMedecin',
        UserRole.admin => '/admin/deconnexion',
      };
      await _api.get(path);
    }

    role = null;
    me = null;
    isAuthenticated = false;
    await _storage.clear();
    notifyListeners();
  }
}

