import 'package:flutter/material.dart';
import 'package:pocketbranch/services/report_service.dart';
import 'package:pocketbranch/services/auth_service.dart';
import 'package:pocketbranch/screens/manager/products_screen.dart';
import 'package:pocketbranch/screens/manager/reports_screen.dart';
import 'package:pocketbranch/screens/manager/stock_adjustment_screen.dart';
import 'package:pocketbranch/screens/login_screen.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  final ReportService _reportService = ReportService();
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    _stats = await _reportService.getDashboardStats();
    setState(() => _isLoading = false);
  }

  void _logout() {
    _authService.logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F1419) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1A1F26) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.dashboard, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Text('Manager Dashboard', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: theme.colorScheme.error),
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Overview', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  GridView.count(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    children: [
                      StatCard(
                        icon: Icons.inventory,
                        title: 'Total Products',
                        value: '${_stats?['total_products'] ?? 0}',
                        color: theme.colorScheme.primary,
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                      StatCard(
                        icon: Icons.receipt_long,
                        title: 'Total Transactions',
                        value: '${_stats?['total_transactions'] ?? 0}',
                        color: const Color(0xFF10B981),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                      StatCard(
                        icon: Icons.warning,
                        title: 'Low Stock Items',
                        value: '${_stats?['low_stock_count'] ?? 0}',
                        color: const Color(0xFFF59E0B),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                      StatCard(
                        icon: Icons.attach_money,
                        title: 'Today\'s Sales',
                        value: '\$${(_stats?['today_sales'] ?? 0.0).toStringAsFixed(2)}',
                        color: const Color(0xFF10B981),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text('Quick Actions', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.2,
                    children: [
                      ActionCard(
                        icon: Icons.inventory_2,
                        title: 'Manage Products',
                        description: 'Add, edit, and delete products',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                      ActionCard(
                        icon: Icons.analytics,
                        title: 'View Reports',
                        description: 'Profit/Loss, stock movement, analytics',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen())),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                      ActionCard(
                        icon: Icons.tune,
                        title: 'Stock Adjustment',
                        description: 'Quick stock level updates',
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StockAdjustmentScreen())),
                        theme: theme,
                        cardColor: cardColor,
                        borderColor: borderColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const StatCard({super.key, required this.icon, required this.title, required this.value, required this.color, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(title, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }
}

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const ActionCard({super.key, required this.icon, required this.title, required this.description, required this.onTap, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 32),
            ),
            const Spacer(),
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(description, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
