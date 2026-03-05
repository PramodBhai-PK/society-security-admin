import 'package:flutter/material.dart';

import '../providers/admin_app_state.dart';

// ─── Pass ─────────────────────────────────────────────────────────────────────
class Pass {
  final String id;
  final String visitorName;
  final String mobile;
  final String purpose;
  final String vehicle;
  final String date;
  final String entryTime;
  final String exitTime;
  final String status;
  final String? actualEntry;
  final String? actualExit;
  final String flat;

  Pass({
    required this.id,
    required this.visitorName,
    required this.mobile,
    required this.purpose,
    required this.vehicle,
    required this.date,
    required this.entryTime,
    required this.exitTime,
    required this.status,
    this.actualEntry,
    this.actualExit,
    required this.flat,
  });

  factory Pass.fromJson(Map<String, dynamic> json) {
    try {
      return Pass(
        id: json['id'] ?? '',
        visitorName: json['visitorName'] ?? '',
        mobile: json['mobile'] ?? '',
        purpose: json['purpose'] ?? '',
        vehicle: json['vehicle'] ?? '',
        date: json['date'] ?? '',
        entryTime: json['entryTime'] ?? '',
        exitTime: json['exitTime'] ?? '',
        status: json['status'] ?? '',
        actualEntry: json['actualEntry'],
        actualExit: json['actualExit'],
        flat: json['flat'] ?? '',
      );
    } catch (e) {
      debugPrint('Error parsing Pass: $e');
      rethrow;
    }
  }
}

// ─── ResidentUser ─────────────────────────────────────────────────────────────
class ResidentUser {
  final String id;
  final String name;
  final String flat;
  final String mobile;
  final String email;
  final String profileImage;

  ResidentUser({
    this.id = '',
    required this.name,
    required this.flat,
    required this.mobile,
    required this.email,
    required this.profileImage,
  });

  factory ResidentUser.fromJson(Map<String, dynamic> json) {
    try {
      return ResidentUser(
        id: (json['id'] ?? json['resident_id'] ?? '').toString(),
        name: json['name'] ?? '',
        flat: json['flat'] ?? (json['resident']?['flat'] ?? ''),
        mobile: json['mobile'] ?? json['phone'] ?? '',
        email: json['email'] ?? '',
        profileImage: json['profileImage'] ?? json['profile_image'] ?? '',
      );
    } catch (e) {
      debugPrint('Error parsing ResidentUser: $e');
      rethrow;
    }
  }

  ResidentUser copyWith({
    String? id,
    String? name,
    String? flat,
    String? mobile,
    String? email,
    String? profileImage,
  }) {
    return ResidentUser(
      id: id ?? this.id,
      name: name ?? this.name,
      flat: flat ?? this.flat,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}

// ─── GuardUser ────────────────────────────────────────────────────────────────
class GuardUser {
  final String id;
  final String name;
  final String position;
  final String location;
  final String mobile;
  final String email;
  final String profileImage;
  final String employeeId;
  final String shift;

  GuardUser({
    this.id = '',
    required this.name,
    required this.position,
    required this.location,
    required this.mobile,
    required this.email,
    required this.profileImage,
    required this.employeeId,
    required this.shift,
  });

  factory GuardUser.fromJson(Map<String, dynamic> json) {
    try {
      return GuardUser(
        id: (json['id'] ?? '').toString(),
        name: json['name'] ?? '',
        position: json['position'] ?? json['status'] ?? '',
        location: json['location'] ?? '',
        mobile: json['mobile'] ?? json['phone'] ?? '',
        email: json['email'] ?? '',
        profileImage: json['profileImage'] ?? json['profile_image'] ?? '',
        employeeId: (json['employee_id'] ?? json['employeeId'] ?? '')
            .toString(),
        shift: json['shift'] ?? json['guard_shift'] ?? '',
      );
    } catch (e) {
      debugPrint('Error parsing GuardUser: $e');
      rethrow;
    }
  }

  GuardUser copyWith({
    String? id,
    String? name,
    String? position,
    String? location,
    String? mobile,
    String? email,
    String? profileImage,
    String? employeeId,
    String? shift,
  }) {
    return GuardUser(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      location: location ?? this.location,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      employeeId: employeeId ?? this.employeeId,
      shift: shift ?? this.shift,
    );
  }
}

// ─── GuardPass ────────────────────────────────────────────────────────────────
class GuardPass {
  final String id;
  final String visitorName;
  final String mobile;
  final String purpose;
  final String vehicle;
  final String flat;
  final String residentName;
  final String date;
  final String entryTime;
  final String exitTime;
  final String status;
  final String? actualEntry;
  final String? duration;

  GuardPass({
    required this.id,
    required this.visitorName,
    required this.mobile,
    required this.purpose,
    required this.vehicle,
    required this.flat,
    required this.residentName,
    required this.date,
    required this.entryTime,
    required this.exitTime,
    required this.status,
    this.actualEntry,
    this.duration,
  });

  factory GuardPass.fromJson(Map<String, dynamic> json) {
    try {
      final resident = json['resident'] as Map<String, dynamic>?;
      final visitDate = json['visit_date'] ?? json['date'];
      final expectedEntry = json['entry_time'] ?? json['entryTime'];
      final expectedExit = json['exit_time'] ?? json['exitTime'];
      final actualEntry =
          json['actual_entry'] ?? json['check_in_time'] ?? json['actualEntry'];
      final actualExit =
          json['actual_exit'] ?? json['check_out_time'] ?? json['actualExit'];

      return GuardPass(
        id: (json['pass_code'] ?? json['id'] ?? '').toString(),
        visitorName: json['visitorName'] ?? json['visitor_name'] ?? '',
        mobile:
            json['mobile'] ??
            json['visitor_mobile'] ??
            json['visitor_phone'] ??
            '',
        purpose: json['purpose'] ?? '',
        vehicle: json['vehicle'] ?? json['vehicle_number'] ?? '',
        flat: json['flat'] ?? resident?['flat'] ?? '',
        residentName: json['residentName'] ?? resident?['name'] ?? '',
        date: json['date'] ?? _formatIsoDate(visitDate),
        entryTime: _formatIsoTime(expectedEntry ?? visitDate),
        exitTime: _formatIsoTime(expectedExit ?? visitDate),
        status: json['status'] ?? '',
        actualEntry: json['actualEntry'] ?? _formatIsoTime(actualEntry),
        duration:
            json['duration'] ??
            _deriveDurationFromRange(actualEntry, actualExit),
      );
    } catch (e) {
      debugPrint('Error parsing GuardPass: $e');
      rethrow;
    }
  }

  GuardPass copyWith({
    String? id,
    String? visitorName,
    String? mobile,
    String? purpose,
    String? vehicle,
    String? flat,
    String? residentName,
    String? date,
    String? entryTime,
    String? exitTime,
    String? status,
    String? actualEntry,
    String? duration,
  }) {
    return GuardPass(
      id: id ?? this.id,
      visitorName: visitorName ?? this.visitorName,
      mobile: mobile ?? this.mobile,
      purpose: purpose ?? this.purpose,
      vehicle: vehicle ?? this.vehicle,
      flat: flat ?? this.flat,
      residentName: residentName ?? this.residentName,
      date: date ?? this.date,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      status: status ?? this.status,
      actualEntry: actualEntry ?? this.actualEntry,
      duration: duration ?? this.duration,
    );
  }
}

// ─── LogEntry ─────────────────────────────────────────────────────────────────
class LogEntry {
  final String id;
  final String passId;
  final String visitorName;
  final String action;
  final String time;
  final String date;
  final String guard;
  final String notes;

  LogEntry({
    required this.id,
    required this.passId,
    required this.visitorName,
    required this.action,
    required this.time,
    required this.date,
    required this.guard,
    required this.notes,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    try {
      final pass = json['pass'] as Map<String, dynamic>?;
      final guard = json['guard_user'] as Map<String, dynamic>?;
      final admin = json['admin'] as Map<String, dynamic>?;
      return LogEntry(
        id: (json['id'] ?? '').toString(),
        passId:
            json['passId'] ??
            pass?['pass_code']?.toString() ??
            json['entity_id']?.toString() ??
            '',
        visitorName: json['visitorName'] ?? pass?['visitor_name'] ?? '',
        action: json['action'] ?? '',
        time: json['time'] ?? _formatIsoTime(json['created_at']),
        date: json['date'] ?? _formatIsoDate(json['created_at']),
        guard: json['guard'] ?? guard?['name'] ?? admin?['name'] ?? '',
        notes:
            json['notes'] ??
            (json['details'] != null ? json['details'].toString() : ''),
      );
    } catch (e) {
      debugPrint('Error parsing LogEntry: $e');
      rethrow;
    }
  }
}

// ─── AdminUser ────────────────────────────────────────────────────────────────
class AdminUser {
  final String name;
  final String email;
  final String role;
  final String profileImage;
  final String phone;
  final String location;
  final String workingHours;

  AdminUser({
    required this.name,
    required this.email,
    required this.role,
    required this.profileImage,
    this.phone = '',
    this.location = '',
    this.workingHours = '',
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final envelope = json['user'] is Map<String, dynamic>
        ? (json['user'] as Map<String, dynamic>)
        : json;
    final name = envelope['name'] ?? '';
    final imageRaw =
        envelope['profile_image'] ?? envelope['profileImage'] ?? '';
    final resolvedImage = (imageRaw is String && imageRaw.isNotEmpty)
        ? imageRaw
        : AdminAppState.avatarUrlForName(name);
    return AdminUser(
      name: name,
      email: envelope['email'] ?? '',
      role: envelope['role'] ?? envelope['type'] ?? '',
      profileImage: resolvedImage,
      phone: envelope['phone'] ?? envelope['mobile'] ?? '',
      location: envelope['location'] ?? '',
      workingHours: envelope['working_hours'] ?? envelope['workingHours'] ?? '',
    );
  }

  AdminUser copyWith({
    String? name,
    String? email,
    String? role,
    String? profileImage,
    String? phone,
    String? location,
    String? workingHours,
  }) {
    return AdminUser(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      workingHours: workingHours ?? this.workingHours,
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────
String _formatIsoDate(dynamic isoString) {
  if (isoString == null) return '';
  final parsed = DateTime.tryParse(isoString.toString());
  if (parsed == null) return '';
  return AdminAppState.formatDate(parsed);
}

String _formatIsoTime(dynamic isoString) {
  if (isoString == null) return '';
  final parsed = DateTime.tryParse(isoString.toString());
  if (parsed == null) return '';
  return AdminAppState.formatTime(parsed);
}

String? _deriveDurationFromRange(dynamic startIso, dynamic endIso) {
  final start = DateTime.tryParse(startIso?.toString() ?? '');
  final end = DateTime.tryParse(endIso?.toString() ?? '');
  if (start == null || end == null) return null;
  final diff = end.difference(start);
  final hours = diff.inHours;
  final minutes = diff.inMinutes.remainder(60);
  if (hours == 0 && minutes == 0) return null;
  return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
}
