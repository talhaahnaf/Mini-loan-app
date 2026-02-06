import '../models/loan_model.dart';

class FakeLoanData {
  static final Map<String, List<Loan>> _userLoans = {};

  static List<Loan> getLoans(String userEmail) {
    return _userLoans[userEmail] ?? [];
  }

  static void addLoan(String userEmail, Loan loan) {
    _userLoans.putIfAbsent(userEmail, () {
      return [];
    });
    _userLoans[userEmail]!.add(loan);
  }

  static bool hasActiveLoan(String userEmail) {
    return getLoans(userEmail).any(
      (loan) =>
          loan.status.toLowerCase() == 'active' ||
          loan.status.toLowerCase() == 'pending',
    );
  }

  static double getAvailableLoanLimit() {
    return 10000;
  }
}
