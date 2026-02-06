import 'package:basic/controllers/storage_controller.dart';
import 'package:basic/data/current_user.dart';
import '../models/loan_model.dart';

class LoanController {
  static const double maxLimit = 10000;
  final StorageController storage = StorageController();

  /// Get loans in last 60 days
  List<Loan> getLoansLast60Days(List<Loan> allLoans) {
    final now = DateTime.now();
    return allLoans.where((l) {
      final createdAt = l.createdAt;
      return now.difference(createdAt).inDays <= 60;
    }).toList();
  }

  /// Total unpaid
  double totalUnpaid(List<Loan> loans) {
    return loans
        .where((l) => l.status != 'Paid')
        .fold(0, (sum, l) => sum + l.amount);
  }

  /// Can take loan?
  bool canTakeLoan({
    required List<Loan> allLoans,
    required double newAmount,
  }) {
    final recent = getLoansLast60Days(allLoans);
    final unpaid = totalUnpaid(recent);

    if (unpaid >= maxLimit) return false;
    if (unpaid + newAmount > maxLimit) return false;

    return true;
  }

  /// Remaining limit
  double remainingLimit(List<Loan> allLoans) {
    final recent = getLoansLast60Days(allLoans);
    final unpaid = totalUnpaid(recent);
    final remaining = maxLimit - unpaid;
    return remaining > 0 ? remaining : 0;
  }

  /// Cooldown check
  bool canReapplyAfterPaid(List<Loan> allLoans) {
    final paidLoans = allLoans.where((l) => l.status == 'Paid').toList();
    if (paidLoans.isEmpty) return true;

    final lastPaid = paidLoans.last.paidAt;
    if (lastPaid == null) return true;

    return DateTime.now().difference(lastPaid).inDays >= 2;
  }

  /// Create loan
  Loan createLoan(double amount) {
    final interest = amount * 0.05;

    return Loan(
      amount: amount,
      interest: interest,
      totalPayable: amount + interest,
      status: 'Active',
      createdAt: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 60)).toIso8601String(),
      paidAt: null,
      userEmail: CurrentUser.email ?? 'unknown@example.com',
    );
  }

  /// Save loans for current user
  Future<void> saveLoans(List<Loan> allLoans) async {
    final email = CurrentUser.email;
    if (email == null) throw Exception('No user logged in');
    await storage.saveLoans(allLoans, email);
  }
}
