import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pocketbranch/services/report_service.dart';
import 'package:pocketbranch/models/product_model.dart';
import 'package:pocketbranch/models/stock_movement_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F1419) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Reports', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.secondary,
          indicatorColor: theme.colorScheme.primary,
          indicatorWeight: 3,
          labelStyle: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Profit & Loss'),
            Tab(text: 'Stock Movement'),
            Tab(text: 'Stock Levels'),
            Tab(text: 'Low Stock'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          ProfitLossTab(),
          StockMovementTab(),
          StockLevelsTab(),
          LowStockTab(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class ProfitLossTab extends StatefulWidget {
  const ProfitLossTab({super.key});

  @override
  State<ProfitLossTab> createState() => _ProfitLossTabState();
}

class _ProfitLossTabState extends State<ProfitLossTab> {
  final ReportService _reportService = ReportService();
  ReportData? _reportData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    _reportData = await _reportService.getProfitLossReport();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1F26) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Summary', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2,
            children: [
              SummaryCard(
                label: 'Total Revenue',
                value: '\$${_reportData!.totalRevenue.toStringAsFixed(2)}',
                icon: Icons.trending_up,
                color: const Color(0xFF10B981),
                theme: theme,
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              SummaryCard(
                label: 'Total Cost',
                value: '\$${_reportData!.totalCost.toStringAsFixed(2)}',
                icon: Icons.trending_down,
                color: theme.colorScheme.error,
                theme: theme,
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              SummaryCard(
                label: 'Net Profit',
                value: '\$${_reportData!.profit.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                color: theme.colorScheme.primary,
                theme: theme,
                cardColor: cardColor,
                borderColor: borderColor,
              ),
              SummaryCard(
                label: 'Profit Margin',
                value: '${_reportData!.profitMargin.toStringAsFixed(1)}%',
                icon: Icons.percent,
                color: const Color(0xFF10B981),
                theme: theme,
                cardColor: cardColor,
                borderColor: borderColor,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text('Recent Transactions (${_reportData!.transactions.length})', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...(_reportData!.transactions.take(10).map((t) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.transactionNumber, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(DateFormat('MMM dd, yyyy - hh:mm a').format(t.createdAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                    ],
                  ),
                ),
                Text('\$${t.total.toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              ],
            ),
          ))),
        ],
      ),
    );
  }
}

class StockMovementTab extends StatefulWidget {
  const StockMovementTab({super.key});

  @override
  State<StockMovementTab> createState() => _StockMovementTabState();
}

class _StockMovementTabState extends State<StockMovementTab> {
  final ReportService _reportService = ReportService();
  List<StockMovementModel> _movements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    setState(() => _isLoading = true);
    _movements = await _reportService.getStockMovementReport();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1F26) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _movements.length,
      itemBuilder: (context, index) {
        final movement = _movements[index];
        final isSale = movement.movementType == 'sale';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSale ? theme.colorScheme.error.withValues(alpha: 0.1) : theme.colorScheme.tertiary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isSale ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isSale ? theme.colorScheme.error : theme.colorScheme.tertiary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movement.productName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(movement.reason, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                    const SizedBox(height: 4),
                    Text(DateFormat('MMM dd, yyyy - hh:mm a').format(movement.createdAt), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${isSale ? '-' : '+'}${movement.quantity}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: isSale ? theme.colorScheme.error : theme.colorScheme.tertiary)),
                  const SizedBox(height: 4),
                  Text('${movement.previousStock} → ${movement.newStock}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class StockLevelsTab extends StatefulWidget {
  const StockLevelsTab({super.key});

  @override
  State<StockLevelsTab> createState() => _StockLevelsTabState();
}

class _StockLevelsTabState extends State<StockLevelsTab> {
  final ReportService _reportService = ReportService();
  List<ProductModel> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    _products = await _reportService.getStockLevelsReport();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1F26) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        final isLowStock = product.currentStock <= product.minStockLevel;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('SKU: ${product.sku} | ${product.category}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isLowStock ? const Color(0xFFF59E0B).withValues(alpha: 0.1) : theme.colorScheme.tertiary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text('${product.currentStock}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: isLowStock ? const Color(0xFFF59E0B) : theme.colorScheme.tertiary)),
                    Text('units', style: theme.textTheme.bodySmall?.copyWith(color: isLowStock ? const Color(0xFFF59E0B) : theme.colorScheme.tertiary)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class LowStockTab extends StatefulWidget {
  const LowStockTab({super.key});

  @override
  State<LowStockTab> createState() => _LowStockTabState();
}

class _LowStockTabState extends State<LowStockTab> {
  final ReportService _reportService = ReportService();
  List<ProductModel> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    _products = await _reportService.getLowStockReport();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1A1F26) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A3340) : const Color(0xFFE8EDF2);

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_products.isEmpty) {
      return Center(child: Text('No low stock items', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF59E0B)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning, color: Color(0xFFF59E0B)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('SKU: ${product.sku} | ${product.category}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                    const SizedBox(height: 4),
                    Text('Min level: ${product.minStockLevel}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text('${product.currentStock}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFF59E0B))),
                    Text('units', style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFFF59E0B))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const SummaryCard({super.key, required this.label, required this.value, required this.icon, required this.color, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
            ],
          ),
        ],
      ),
    );
  }
}
