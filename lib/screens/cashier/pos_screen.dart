import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pocketbranch/models/product_model.dart';
import 'package:pocketbranch/models/transaction_model.dart';
import 'package:pocketbranch/services/product_service.dart';
import 'package:pocketbranch/services/transaction_service.dart';
import 'package:pocketbranch/services/auth_service.dart';
import 'package:pocketbranch/screens/cashier/transaction_history_screen.dart';
import 'package:pocketbranch/screens/login_screen.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final ProductService _productService = ProductService();
  final TransactionService _transactionService = TransactionService();
  final AuthService _authService = AuthService();
  
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  final List<CartItem> _cart = [];
  String _searchQuery = '';
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    _products = await _productService.getAllProducts();
    _filteredProducts = _products;
    setState(() => _isLoading = false);
  }

  void _searchProducts(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = _products.where((p) =>
          p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.sku.toLowerCase().contains(query.toLowerCase()) ||
          (p.barcode?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();
      }
    });
  }

  void _addToCart(ProductModel product) {
    if (product.currentStock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product out of stock')),
      );
      return;
    }

    final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
    setState(() {
      if (existingIndex != -1) {
        if (_cart[existingIndex].quantity < product.currentStock) {
          _cart[existingIndex].quantity++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cannot exceed available stock')),
          );
        }
      } else {
        _cart.add(CartItem(product: product, quantity: 1));
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() => _cart.removeAt(index));
  }

  void _updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _removeFromCart(index);
      return;
    }
    if (newQuantity > _cart[index].product.currentStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot exceed available stock')),
      );
      return;
    }
    setState(() => _cart[index].quantity = newQuantity);
  }

  double get _subtotal => _cart.fold(0, (sum, item) => sum + (item.product.sellingPrice * item.quantity));
  double get _tax => _subtotal * 0.1;
  double get _total => _subtotal + _tax;

  Future<void> _checkout() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty')),
      );
      return;
    }

    final items = _cart.map((item) => TransactionItem(
      productId: item.product.id,
      productName: item.product.name,
      quantity: item.quantity,
      price: item.product.sellingPrice,
      subtotal: item.product.sellingPrice * item.quantity,
    )).toList();

    try {
      await _transactionService.createTransaction(
        items: items,
        subtotal: _subtotal,
        tax: _tax,
        discount: 0,
        total: _total,
        paymentMethod: 'Cash',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction completed successfully')),
        );
        setState(() => _cart.clear());
        await _loadProducts();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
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
            Icon(Icons.point_of_sale, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Text('Point of Sale', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: theme.colorScheme.onSurface),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionHistoryScreen())),
          ),
          IconButton(
            icon: Icon(Icons.logout, color: theme.colorScheme.error),
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _searchProducts,
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: Icon(Icons.search, color: theme.colorScheme.secondary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: theme.colorScheme.primary, width: 2)),
                      filled: true,
                      fillColor: cardColor,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredProducts.isEmpty
                          ? Center(child: Text('No products found', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary)))
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.75),
                              itemCount: _filteredProducts.length,
                              itemBuilder: (context, index) => ProductCard(
                                product: _filteredProducts[index],
                                onTap: () => _addToCart(_filteredProducts[index]),
                                theme: theme,
                                cardColor: cardColor,
                                borderColor: borderColor,
                              ),
                            ),
                ),
              ],
            ),
          ),
          Container(width: 1, color: borderColor),
          SizedBox(
            width: 400,
            child: CartPanel(
              cart: _cart,
              subtotal: _subtotal,
              tax: _tax,
              total: _total,
              onRemove: _removeFromCart,
              onUpdateQuantity: _updateQuantity,
              onCheckout: _checkout,
              theme: theme,
              cardColor: cardColor,
              borderColor: borderColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, required this.quantity});
}

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const ProductCard({super.key, required this.product, required this.onTap, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.currentStock <= product.minStockLevel;
    final isOutOfStock = product.currentStock <= 0;

    return InkWell(
      onTap: isOutOfStock ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Center(child: Icon(Icons.inventory_2, size: 48, color: theme.colorScheme.primary)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('SKU: ${product.sku}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('\$${product.sellingPrice.toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOutOfStock ? theme.colorScheme.error.withValues(alpha: 0.1) : isLowStock ? const Color(0xFFF59E0B).withValues(alpha: 0.1) : theme.colorScheme.tertiary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('${product.currentStock}', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: isOutOfStock ? theme.colorScheme.error : isLowStock ? const Color(0xFFF59E0B) : theme.colorScheme.tertiary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartPanel extends StatelessWidget {
  final List<CartItem> cart;
  final double subtotal;
  final double tax;
  final double total;
  final Function(int) onRemove;
  final Function(int, int) onUpdateQuantity;
  final VoidCallback onCheckout;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const CartPanel({super.key, required this.cart, required this.subtotal, required this.tax, required this.total, required this.onRemove, required this.onUpdateQuantity, required this.onCheckout, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: borderColor))),
          child: Row(
            children: [
              Icon(Icons.shopping_cart, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text('Cart (${cart.length})', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Expanded(
          child: cart.isEmpty
              ? Center(child: Text('Cart is empty', style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.length,
                  itemBuilder: (context, index) => CartItemCard(
                    item: cart[index],
                    onRemove: () => onRemove(index),
                    onUpdateQuantity: (qty) => onUpdateQuantity(index, qty),
                    theme: theme,
                    cardColor: cardColor,
                    borderColor: borderColor,
                  ),
                ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            border: Border(top: BorderSide(color: borderColor)),
          ),
          child: Column(
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Subtotal', style: theme.textTheme.bodyLarge), Text('\$${subtotal.toStringAsFixed(2)}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Tax (10%)', style: theme.textTheme.bodyLarge), Text('\$${tax.toStringAsFixed(2)}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600))]),
              const SizedBox(height: 12),
              Container(height: 1, color: borderColor),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), Text('\$${total.toStringAsFixed(2)}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary))]),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: cart.isEmpty ? null : onCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    disabledBackgroundColor: borderColor,
                  ),
                  child: const Text('Complete Transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onRemove;
  final Function(int) onUpdateQuantity;
  final ThemeData theme;
  final Color cardColor;
  final Color borderColor;

  const CartItemCard({super.key, required this.item, required this.onRemove, required this.onUpdateQuantity, required this.theme, required this.cardColor, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(item.product.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis)),
              IconButton(icon: Icon(Icons.delete, color: theme.colorScheme.error, size: 20), onPressed: onRemove, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, size: 24),
                    onPressed: () => onUpdateQuantity(item.quantity - 1),
                    color: theme.colorScheme.primary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${item.quantity}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, size: 24),
                    onPressed: () => onUpdateQuantity(item.quantity + 1),
                    color: theme.colorScheme.primary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Text('\$${(item.product.sellingPrice * item.quantity).toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ],
          ),
        ],
      ),
    );
  }
}
