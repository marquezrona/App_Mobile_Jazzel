import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/demo_product.dart';
import '../models/demo_transaction.dart';
import '../services/demo_database.dart';

part 'dashboard/menus/dashboard_overview.dart';
part 'dashboard/menus/barang.dart';
part 'dashboard/menus/stok_rendah.dart';
part 'dashboard/menus/laporan.dart';
part 'dashboard/menus/transaksi.dart';
part 'dashboard/menus/navigasi.dart';

const Color _brandRed = Color(0xFFB63E43);
const Color _deepRed = Color(0xFF842B2D);
const Color _gold = Color(0xFFE6B75A);
const Color _pageBackground = Color(0xFFF7F3F1);
const Color _textColor = Color(0xFF292525);
const Color _mutedColor = Color(0xFF777170);

enum _DashboardSection { dashboard, barang, stokRendah, laporan, transaksi }

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.account});

  final Account account;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  _DashboardSection _selectedSection = _DashboardSection.dashboard;
  final List<_Product> _products = List.of(_sampleProducts);
  final List<DemoTransaction> _transactions = [];
  final List<_CartLine> _cart = [];
  bool _isLoading = true;
  String? _loadError;

  static const List<_Product> _sampleProducts = [
    _Product(
      id: 'sample-aqua',
      name: 'aqua',
      description: 'aqua botol',
      code: '12345',
      category: 'Air Mineral & Minuman',
      price: 100000,
      stock: 18,
    ),
    _Product(
      id: 'sample-roma-kelapa',
      name: 'Roma Kelapa',
      description: '',
      code: '-',
      category: 'Tanpa kategori',
      price: 10000,
      stock: 49,
    ),
    _Product(
      id: 'sample-pop-mie',
      name: 'Pop Mie',
      description: '',
      code: '-',
      category: 'alat elektronik',
      price: 8000,
      stock: 30,
    ),
    _Product(
      id: 'sample-ladaku',
      name: 'Ladaku',
      description: 'Per Bungkus',
      code: '-',
      category: 'Bumbu & Rempah',
      price: 1000,
      stock: 50,
    ),
    _Product(
      id: 'sample-masako-ayam',
      name: 'Masako Ayam',
      description: 'Per Renteng',
      code: '-',
      category: 'Bumbu & Rempah',
      price: 8000,
      stock: 10,
    ),
    _Product(
      id: 'sample-teh-pucuk',
      name: 'Teh Pucuk',
      description: 'Ukuran Sedang',
      code: '-',
      category: 'Tanpa kategori',
      price: 5000,
      stock: 50,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadDemoData();
  }

  Future<void> _loadDemoData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final snapshot = await DemoDatabase.loadStore(
        accountEmail: widget.account.email,
        initialProducts: _sampleProducts,
      );
      if (!mounted) return;
      setState(() {
        _products
          ..clear()
          ..addAll(snapshot.products);
        _transactions
          ..clear()
          ..addAll(snapshot.transactions);
        _isLoading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _DashboardHeader(
              lowStockCount: _products
                  .where((product) => product.stock < 10)
                  .length,
              onNotifications: _showLowStockNotifications,
              onLogout: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                  ? _StorageErrorView(
                      message: _loadError!,
                      onRetry: _loadDemoData,
                    )
                  : _buildSelectedPage(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _DashboardNavigation(
        selectedSection: _selectedSection,
        onSelect: _selectSection,
      ),
    );
  }

  Widget _buildSelectedPage() {
    switch (_selectedSection) {
      case _DashboardSection.dashboard:
        return _DashboardOverview(
          products: _products,
          transactions: _transactions,
        );
      case _DashboardSection.barang:
        return _BarangPage(
          products: _products,
          onAdd: () => _showProductForm(),
          onView: _showProductDetails,
          onEdit: _showProductForm,
          onDelete: _deleteProduct,
        );
      case _DashboardSection.stokRendah:
        return _LowStockPage(
          products: _products.where((product) => product.stock < 10).toList(),
        );
      case _DashboardSection.laporan:
        return _LaporanPage(products: _products, transactions: _transactions);
      case _DashboardSection.transaksi:
        return _TransactionPage(
          products: _products,
          cart: _cart,
          onAddToCart: _addToCart,
          onChangeQuantity: _changeCartQuantity,
          onClearCart: _clearCart,
          onCompleteSale: _completeSale,
        );
    }
  }

  void _selectSection(_DashboardSection section) {
    setState(() {
      _selectedSection = section;
    });
  }

  void _showLowStockNotifications() {
    final lowStockProducts = _products
        .where((product) => product.stock < 10)
        .toList();
    if (lowStockProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada barang dengan stok di bawah 10')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Notifikasi Stok Rendah'),
        content: SizedBox(
          width: 320,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: lowStockProducts.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final product = lowStockProducts[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.warning_amber_outlined,
                    color: _brandRed,
                  ),
                  title: Text(product.name),
                  subtitle: Text('${product.stock} stok tersisa'),
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _selectSection(_DashboardSection.stokRendah);
            },
            child: const Text('Lihat stok rendah'),
          ),
        ],
      ),
    );
  }

  void _addToCart(_Product product) {
    final index = _cart.indexWhere((line) => line.product.id == product.id);
    final quantityInCart = index < 0 ? 0 : _cart[index].quantity;
    if (quantityInCart >= product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${product.name} tidak mencukupi')),
      );
      return;
    }
    setState(() {
      if (index >= 0) {
        _cart[index].quantity += 1;
      } else {
        _cart.add(_CartLine(product));
      }
    });
  }

  void _changeCartQuantity(_Product product, int amount) {
    final index = _cart.indexWhere((line) => line.product.id == product.id);
    if (index < 0) return;
    if (amount > 0 && _cart[index].quantity + amount > product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${product.name} tidak mencukupi')),
      );
      return;
    }
    setState(() {
      _cart[index].quantity += amount;
      if (_cart[index].quantity <= 0) {
        _cart.removeAt(index);
      }
    });
  }

  void _clearCart() {
    setState(_cart.clear);
  }

  Future<void> _showProductForm([_Product? existingProduct]) async {
    final product = await showDialog<_Product>(
      context: context,
      builder: (context) => _ProductFormDialog(product: existingProduct),
    );
    if (product == null || !mounted) return;

    final updatedProducts = List<_Product>.of(_products);
    if (existingProduct == null) {
      updatedProducts.add(product);
    } else {
      final index = updatedProducts.indexWhere(
        (item) => item.id == existingProduct.id,
      );
      if (index >= 0) updatedProducts[index] = product;
    }
    try {
      await _saveStore(products: updatedProducts);
      if (mounted) {
        setState(() {
          _products
            ..clear()
            ..addAll(updatedProducts);
        });
      }
    } on Exception catch (error) {
      if (mounted) _showStorageError('Barang gagal disimpan', error);
    }
  }

  void _showProductDetails(_Product product) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Text(
          'Kategori: ${product.category}\n'
          'Kode barang: ${product.code}\n'
          'Harga: ${_formatRupiah(product.price)}\n'
          'Stok: ${product.stock}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(_Product product) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('Barang "${product.name}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;
    final updatedProducts = _products
        .where((item) => item.id != product.id)
        .toList();
    try {
      await _saveStore(products: updatedProducts);
      if (mounted) {
        setState(() {
          _products
            ..clear()
            ..addAll(updatedProducts);
          _cart.removeWhere((line) => line.product.id == product.id);
        });
      }
    } on Exception catch (error) {
      if (mounted) _showStorageError('Barang gagal dihapus', error);
    }
  }

  Future<void> _completeSale(DemoTransaction transaction) async {
    final updatedProducts = _products.map((product) {
      final soldQuantity = transaction.items
          .where((item) => item.productId == product.id)
          .fold<int>(0, (total, item) => total + item.quantity);
      if (soldQuantity > product.stock) {
        throw Exception('Stok ${product.name} tidak mencukupi');
      }
      return product.copyWith(stock: product.stock - soldQuantity);
    }).toList();
    final updatedTransactions = [..._transactions, transaction];

    await DemoDatabase.saveStore(
      accountEmail: widget.account.email,
      products: updatedProducts,
      transactions: updatedTransactions,
    );
    if (!mounted) return;
    setState(() {
      _products
        ..clear()
        ..addAll(updatedProducts);
      _transactions
        ..clear()
        ..addAll(updatedTransactions);
    });
  }

  Future<void> _saveStore({required List<_Product> products}) =>
      DemoDatabase.saveStore(
        accountEmail: widget.account.email,
        products: products,
        transactions: _transactions,
      );

  void _showStorageError(String action, Object error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$action: $error')));
  }
}

class _StorageErrorView extends StatelessWidget {
  const _StorageErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_outlined, color: _brandRed, size: 36),
            const SizedBox(height: 8),
            const Text(
              'Data demo tidak dapat dimuat',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.lowStockCount,
    required this.onNotifications,
    required this.onLogout,
  });

  final int lowStockCount;
  final VoidCallback onNotifications;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: _brandRed,
      child: Row(
        children: [
          Image.asset(
            'assets/images/jazeel_logo.png',
            width: 42,
            height: 42,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Toko Jazzel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Menia - Sabu Raijua',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: onNotifications,
            visualDensity: VisualDensity.compact,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  lowStockCount > 0
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_none,
                  color: Colors.white,
                  size: 23,
                ),
                if (lowStockCount > 0)
                  Positioned(
                    top: -7,
                    right: -8,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 17,
                        minHeight: 17,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        lowStockCount > 99 ? '99+' : '$lowStockCount',
                        style: const TextStyle(
                          color: _deepRed,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: onLogout,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.logout, color: Colors.white, size: 21),
          ),
        ],
      ),
    );
  }
}

typedef _Product = DemoProduct;

class _CartLine {
  _CartLine(this.product);

  final _Product product;
  int quantity = 1;
}

String _formatRupiah(int amount) {
  final digits = amount.toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp $formatted';
}

String _formatDateTime(DateTime dateTime) {
  final date = dateTime.toLocal();
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$day/$month/${date.year} $hour:$minute';
}

DateTime _periodStart(DateTime date, String grouping) {
  switch (grouping) {
    case 'Minggu':
      final day = DateTime(date.year, date.month, date.day);
      return day.subtract(Duration(days: day.weekday - DateTime.monday));
    case 'Bulan':
      return DateTime(date.year, date.month);
    default:
      return DateTime(date.year, date.month, date.day);
  }
}

DateTime _periodEnd(DateTime date, String grouping) {
  switch (grouping) {
    case 'Minggu':
      return _periodStart(date, grouping).add(const Duration(days: 7));
    case 'Bulan':
      return DateTime(date.year, date.month + 1);
    default:
      return _periodStart(date, grouping).add(const Duration(days: 1));
  }
}
