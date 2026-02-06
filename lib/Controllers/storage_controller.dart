import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/loan_model.dart';
import '../models/user_model.dart';

class StorageController {
  // ---------------- USER ----------------
  /// Save current user
  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode({
      'name': user.name,
      'email': user.email,
      'password': user.password,
    });
    await prefs.setString('user', data);
  }

  /// Get current user
  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('user');
    if (data == null) return null;

    final map = jsonDecode(data);
    return User(
      name: map['name'],
      email: map['email'],
      password: map['password'],
    );
  }

  /// Clear current user
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // ---------------- LOANS ----------------
  /// Save loans for a specific user
  Future<void> saveLoans(List<Loan> loans, String email) async {
    final prefs = await SharedPreferences.getInstance();

    final data = loans.map((l) {
      return {
        'amount': l.amount,
        'interest': l.interest,
        'totalPayable': l.totalPayable,
        'status': l.status,
        'dueDate': l.dueDate,
        'createdAt': l.createdAt.toIso8601String(),
        'paidAt': l.paidAt?.toIso8601String(),
        'userEmail': l.userEmail,
      };
    }).toList();

    await prefs.setString('loans_$email', jsonEncode(data));
  }

  /// Get loans for a specific user
  Future<List<Loan>> getLoans([String? email]) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null) return [];

    final dynamic raw = prefs.get('loans_$email');

    // 🚨 OLD DATA (List<String>) → discard safely
    if (raw is List<String>) {
      await prefs.remove('loans_$email');
      return [];
    }

    // ✅ NEW DATA (JSON String)
    if (raw is String) {
      final List list = jsonDecode(raw);
      return list.map((e) {
        return Loan(
          amount: e['amount'],
          interest: e['interest'],
          totalPayable: e['totalPayable'],
          status: e['status'],
          dueDate: e['dueDate'],
          createdAt: DateTime.parse(e['createdAt']),
          paidAt: e['paidAt'] != null ? DateTime.parse(e['paidAt']) : null,
          userEmail: e['userEmail'],
        );
      }).toList();
    }

    return [];
  }

  /// Clear loans for a specific user or all users
  Future<void> clearLoans({String? email}) async {
    final prefs = await SharedPreferences.getInstance();
    if (email != null) {
      await prefs.remove('loans_$email');
    } else {
      final keys = prefs.getKeys().where((key) => key.startsWith('loans_'));
      for (final key in keys) {
        await prefs.remove(key);
      }
    }
  }
}
