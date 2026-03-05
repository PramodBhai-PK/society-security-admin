import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/admin_api.dart';
import '../models/admin_models.dart';

class AdminAppState extends ChangeNotifier {
  final AdminApiClient _apiClient = AdminApiClient(
    baseUrl: 'https://gatepass.pkbhai.com/api/v1',
  );
  final List<ResidentUser> _residents = [];
  final List<GuardUser> _guards = [];
  final List<GuardPass> _passes = [];
  final List<LogEntry> _logs = [];
  AdminUser? _admin;
  String? _authToken;

  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;

  bool get isInitializing => _isLoading && !_isInitialized;
  bool get isReady => _isInitialized && _error == null;
  bool get hasError => _error != null;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => (_authToken ?? '').isNotEmpty;
  String? get errorMessage => _error;

  List<ResidentUser> get residents => List.unmodifiable(_residents);
  List<GuardUser> get guards => List.unmodifiable(_guards);
  List<GuardPass> get passes => List.unmodifiable(_passes);
  List<LogEntry> get logs => List.unmodifiable(_logs);
  AdminUser? get admin => _admin;

  Future<void> initialize({bool force = false}) async {
    if (_isLoading) return;
    if (_isInitialized && !force) return;
    _isLoading = true;
    notifyListeners();
    try {
      if (_authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        _authToken = prefs.getString('admin_token');
      }

      final results = await Future.wait<List<Map<String, dynamic>>>([
        _apiClient.fetchResidents(token: _authToken),
        _apiClient.fetchGuards(token: _authToken),
        _apiClient.fetchPasses(token: _authToken),
        _apiClient.fetchLogs(token: _authToken),
      ]);

      _residents
        ..clear()
        ..addAll(results[0].map(ResidentUser.fromJson));
      _guards
        ..clear()
        ..addAll(results[1].map(GuardUser.fromJson));
      _passes
        ..clear()
        ..addAll(results[2].map(GuardPass.fromJson));
      _logs
        ..clear()
        ..addAll(results[3].map(LogEntry.fromJson));

      if (isAuthenticated) {
        _admin = await _fetchAdminProfileWithFallback();
      } else {
        _admin = null;
      }

      _error = null;
    } on ApiException catch (e) {
      _error = _readableApiError(e);
    } catch (e) {
      _error = 'Failed to load data from gatepass.pkbhai.com. ${e.toString()}';
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  String _readableApiError(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 504) {
        return 'Server timeout (504). Please retry in a moment.';
      }
      if (error.message.isNotEmpty) return error.message;
      return 'Request failed (${error.statusCode ?? 'unknown'}).';
    }
    if (error is TimeoutException) {
      return 'Request timed out. Please check your connection and retry.';
    }
    return error.toString();
  }

  Future<void> loginAdmin({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final auth = await _apiClient.loginAdmin(
        email: email,
        password: password,
      );
      _authToken = auth.token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('admin_token', _authToken!);

      if (auth.user.isNotEmpty) {
        _admin = AdminUser.fromJson(auth.user);
      } else {
        _admin = await _fetchAdminProfileWithFallback();
      }

      await initialize(force: true);
    } on ApiException catch (e) {
      _error = _readableApiError(e);
    } catch (e) {
      _error = 'Login failed. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_isLoading) return;
    _authToken = null;
    _admin = null;
    _error = null;
    _residents.clear();
    _guards.clear();
    _passes.clear();
    _logs.clear();
    _isInitialized = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    await initialize(force: true);
  }

  Future<Map<String, dynamic>?> createResidentRemote(
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.createResident(
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<Map<String, dynamic>?> updateResidentRemote(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.updateResident(
      id: id,
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<void> deleteResidentRemote(String id) async {
    if (!isAuthenticated) return;
    await _apiClient.deleteResident(id: id, token: _authToken!);
    await initialize(force: true);
  }

  Future<Map<String, dynamic>?> createGuardRemote(
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.createGuard(
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<Map<String, dynamic>?> updateGuardRemote(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.updateGuard(
      id: id,
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<void> deleteGuardRemote(String id) async {
    if (!isAuthenticated) return;
    await _apiClient.deleteGuard(id: id, token: _authToken!);
    await initialize(force: true);
  }

  Future<Map<String, dynamic>?> createPassRemote(
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.createPass(
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<Map<String, dynamic>?> updatePassRemote(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.updatePass(
      id: id,
      payload: payload,
      token: _authToken!,
    );
    await initialize(force: true);
    return res;
  }

  Future<void> deletePassRemote(String id) async {
    if (!isAuthenticated) return;
    await _apiClient.deletePass(id: id, token: _authToken!);
    await initialize(force: true);
  }

  Future<Map<String, dynamic>?> checkInPassRemote(String id) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.checkInPass(id: id, token: _authToken!);
    await initialize(force: true);
    return res;
  }

  Future<Map<String, dynamic>?> checkOutPassRemote(String id) async {
    if (!isAuthenticated) return null;
    final res = await _apiClient.checkOutPass(id: id, token: _authToken!);
    await initialize(force: true);
    return res;
  }

  Future<Map<String, dynamic>?> updateAdminProfileRemote(
    Map<String, dynamic> payload, {
    AdminUser? localFallback,
  }) async {
    if (!isAuthenticated) return null;
    try {
      final updated = await _apiClient.updateAdminProfile(
        payload: payload,
        token: _authToken!,
      );
      _admin = AdminUser.fromJson(updated);
      _error = null;
      notifyListeners();
      return updated;
    } on ApiException catch (e) {
      if (localFallback != null) {
        _admin = localFallback;
        notifyListeners();
      }
      _error = _readableApiError(e);
      return null;
    } catch (e) {
      if (localFallback != null) {
        _admin = localFallback;
        notifyListeners();
      }
      _error = 'Profile update failed. ${e.toString()}';
      return null;
    }
  }

  Future<AdminUser> _fetchAdminProfileWithFallback() async {
    try {
      final me = await _apiClient.fetchMe(token: _authToken!);
      return AdminUser.fromJson(me);
    } catch (_) {
      return AdminUser(
        name: 'Admin User',
        email: 'admin@gatepass.com',
        role: 'Super Admin',
        profileImage: avatarUrlForName('Admin User'),
        phone: '+91 9876543210',
        location: 'Admin Office',
        workingHours: '9:00 AM - 6:00 PM',
      );
    }
  }

  void addResident(ResidentUser user) {
    if (!isAuthenticated) return;
    _residents.add(user);
    notifyListeners();
  }

  void updateResident(ResidentUser original, ResidentUser updated) {
    final index = _residents.indexOf(original);
    if (index == -1) return;
    _residents[index] = updated;
    notifyListeners();
  }

  void deleteResident(ResidentUser resident) {
    _residents.remove(resident);
    notifyListeners();
  }

  void addGuard(GuardUser guard) {
    if (!isAuthenticated) return;
    _guards.add(guard);
    notifyListeners();
  }

  void updateGuard(GuardUser original, GuardUser updated) {
    final index = _guards.indexOf(original);
    if (index == -1) return;
    _guards[index] = updated;
    notifyListeners();
  }

  void deleteGuard(GuardUser guard) {
    _guards.remove(guard);
    notifyListeners();
  }

  void updateGuardShift(GuardUser guard, String shift) {
    updateGuard(guard, guard.copyWith(shift: shift));
  }

  void addPass(GuardPass pass) {
    _passes.insert(0, pass);
    notifyListeners();
  }

  void updatePassStatus(
    String passId,
    String status, {
    String? actualEntry,
    String? duration,
    bool createLog = true,
  }) {
    final index = _passes.indexWhere((pass) => pass.id == passId);
    if (index == -1) return;
    final current = _passes[index];
    final updated = current.copyWith(
      status: status,
      actualEntry: actualEntry ?? current.actualEntry,
      duration: duration ?? current.duration,
    );
    _passes[index] = updated;
    if (createLog) {
      _logs.insert(0, _buildLogEntry(updated, status));
    }
    notifyListeners();
  }

  void checkOutPass(String passId) {
    final exitTime = formatTime(DateTime.now());
    updatePassStatus(
      passId,
      'checked-out',
      duration: 'Visited until $exitTime',
    );
  }

  GuardPass? getPassById(String passId) {
    for (final pass in _passes) {
      if (pass.id == passId) return pass;
    }
    return null;
  }

  void updateAdmin(AdminUser updated) {
    _admin = updated;
    notifyListeners();
  }

  void addLogEntry(LogEntry entry) {
    _logs.insert(0, entry);
    notifyListeners();
  }

  LogEntry _buildLogEntry(GuardPass pass, String status) {
    final now = DateTime.now();
    final action = status == 'checked-out' ? 'check-out' : 'check-in';
    return LogEntry(
      id: 'LOG-${now.millisecondsSinceEpoch}',
      passId: pass.id,
      visitorName: pass.visitorName,
      action: action,
      time: formatTime(now),
      date: formatDate(now),
      guard: _guards.isNotEmpty ? _guards.first.name : 'Security',
      notes: action == 'check-in'
          ? 'Visitor entered ${pass.flat}'
          : 'Visitor left ${pass.flat}',
    );
  }

  static String avatarUrlForName(String name) {
    final encoded = Uri.encodeComponent(name.isEmpty ? 'User' : name);
    return 'https://ui-avatars.com/api/?background=7B1FA2&color=ffffff&name=$encoded';
  }

  static String formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static String formatDate(DateTime dateTime) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }
}
