import 'package:basic/data/current_user.dart';
import 'package:basic/views/loan_history_screen.dart';
import 'package:basic/views/login_screen.dart';
import 'package:flutter/material.dart';
import '../controllers/loan_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/storage_controller.dart';
import '../models/loan_model.dart';
import '../models/user_model.dart';
import 'apply_loan_screen.dart';
import 'loan_status_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key); // Removed user parameter

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final AuthController authController = AuthController();
  final LoanController loanController = LoanController();
  final StorageController storage = StorageController();

  User? user;
  List<Loan> loans = [];
  bool isLoading = true;

  double remainingLimit = LoanController.maxLimit;
  bool canApply = true;
  String limitMessage = '';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    User? savedUser = await storage.getUser();

    if (savedUser == null) {
      if (!mounted) return;
      setState(() => isLoading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    // Restore session
    CurrentUser.email = savedUser.email;

    List<Loan> savedLoans = await storage.getLoans(savedUser.email);

    double remaining = loanController.remainingLimit(savedLoans);
    bool eligible = loanController.canReapplyAfterPaid(savedLoans);

    setState(() {
      user = savedUser;
      loans = savedLoans;
      remainingLimit = remaining;
      canApply = eligible && remaining > 0;
      limitMessage = !eligible
          ? 'You can apply 2 days after your last repayment'
          : remaining <= 0
              ? 'Loan limit exceeded (10,000 in 2 months)'
              : '';
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    Loan lastLoan = loans.isNotEmpty
        ? loans.last
        : Loan(
            amount: 0,
            interest: 0,
            totalPayable: 0,
            status: 'No Loan',
            dueDate: '-',
            createdAt: DateTime.now(),
            userEmail: '',
          );

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeTab(lastLoan),
            _buildProfileTab(lastLoan),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ---------------- HOME TAB ----------------
  Widget _buildHomeTab(Loan lastLoan) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          elevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            'Mini Loan',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Welcome back, ${user!.name.split(' ').first}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage your loans easily',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 28),
              _buildLimitCard(context),
              if (limitMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    limitMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
              const SizedBox(height: 32),
              _buildActionButton(
                context: context,
                icon: Icons.history,
                title: 'Loan History',
                subtitle: 'View all your previous loans',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoanHistoryScreen(loans: loans),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildActionButton(
                context: context,
                icon: Icons.add_circle_outline,
                title: 'Apply for Loan',
                subtitle: 'Get instant loan up to your limit',
                primary: true,
                onTap: canApply
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ApplyLoanScreen(onLoanApplied: addLoan),
                          ),
                        );
                      }
                    : null,
              ),
              const SizedBox(height: 16),
              _buildActionButton(
                context: context,
                icon: Icons.receipt_long_outlined,
                title: 'My Loan Status',
                subtitle: lastLoan.status == 'No Loan'
                    ? 'No active loan'
                    : 'Check your current loan',
                onTap: loans.isNotEmpty
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LoanStatusScreen(loan: lastLoan),
                          ),
                        )
                    : null,
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    bool primary = false,
    VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: isEnabled
                ? (primary
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.grey.shade100)
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
            border: primary
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary, width: 1.5)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: isEnabled
                      ? (primary
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[800])
                      : Colors.grey[500],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isEnabled ? null : Colors.grey[600],
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color:
                                isEnabled ? Colors.grey[700] : Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: isEnabled ? Colors.grey[600] : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- PROFILE TAB ----------------
  Widget _buildProfileTab(Loan lastLoan) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 58,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.person,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            user!.name,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            user!.email,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[700],
                ),
          ),
          const SizedBox(height: 40),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last Loan Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 20),
                  _buildInfoRow('Amount', '৳${lastLoan.amount.toInt()}'),
                  _buildInfoRow('Interest', '৳${lastLoan.interest.toInt()}'),
                  _buildInfoRow(
                      'Total Payable', '৳${lastLoan.totalPayable.toInt()}'),
                  const Divider(height: 32),
                  _buildInfoRow(
                    'Status',
                    lastLoan.status,
                    color: _getStatusColor(lastLoan.status),
                  ),
                  _buildInfoRow('Due Date', lastLoan.dueDate),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),

          // -------- LOGOUT BUTTON --------
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _logout(context),
            child: const Text(
              'Log Out',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _buildLimitCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            'Available Loan Limit',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Text(
            '৳${remainingLimit.toInt()}',
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void addLoan(Loan newLoan) async {
    setState(() => loans.add(newLoan));
    if (CurrentUser.email != null) {
      await storage.saveLoans(loans, CurrentUser.email!);
    }
    // Update limit and eligibility after new loan
    loadData();
  }

  // -------- LOGOUT LOGIC --------
  void _logout(BuildContext context) {
    CurrentUser.email = null;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}
