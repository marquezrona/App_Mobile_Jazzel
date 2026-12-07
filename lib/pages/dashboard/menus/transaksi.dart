part of '../../dashboard.page.dart';

class _TransactionPage extends StatefulWidget {
  const _TransactionPage({
    required this.products,
    required this.cart,
    required this.onAddToCart,
    required this.onChangeQuantity,
    required this.onClearCart,
    required this.onCompleteSale,
  });

  final List<_Product> products;
  final List<_CartLine> cart;
  final ValueChanged<_Product> onAddToCart;
  final void Function(_Product product, int amount) onChangeQuantity;
  final VoidCallback onClearCart;
  final Future<void> Function(DemoTransaction transaction) onCompleteSale;

  @override
  State<_TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<_TransactionPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _paidController = TextEditingController();
  final TextEditingController _extraCostController = TextEditingController(
    text: '0',
  );
  String _query = '';
  String _paymentMethod = 'Tunai';

  int get _subtotal => widget.cart.fold(
    0,
    (total, line) => total + line.product.price * line.quantity,
  );

  int get _extraCost => int.tryParse(_extraCostController.text) ?? 0;
  int get _total => _subtotal + _extraCost;
  int get _paid => int.tryParse(_paidController.text) ?? 0;

  @override
  void dispose() {
    _searchController.dispose();
    _barcodeController.dispose();
    _paidController.dispose();
    _extraCostController.dispose();
    super.dispose();
  }

  void _addBarcode() {
    final code = _barcodeController.text.trim();
    final match = widget.products.where((product) => product.code == code);
    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang dengan kode tersebut tidak ditemukan'),
        ),
      );
      return;
    }
    widget.onAddToCart(match.first);
    _barcodeController.clear();
  }

  Future<void> _pay() async {
    if (widget.cart.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Keranjang masih kosong')));
      return;
    }
    if (_paymentMethod == 'Tunai' && _paid < _total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uang dibayar belum mencukupi')),
      );
      return;
    }

    final transaction = DemoTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      paymentMethod: _paymentMethod,
      items: widget.cart
          .map(
            (line) => DemoSaleLine(
              productId: line.product.id,
              productName: line.product.name,
              unitPrice: line.product.price,
              quantity: line.quantity,
            ),
          )
          .toList(),
      subtotal: _subtotal,
      extraCost: _extraCost,
      total: _total,
    );
    try {
      await widget.onCompleteSale(transaction);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaksi gagal disimpan: $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi Berhasil')),
    );
    widget.onClearCart();
    _paidController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = widget.products
        .where(
          (product) =>
              product.name.toLowerCase().contains(_query.toLowerCase()) ||
              product.category.toLowerCase().contains(_query.toLowerCase()) ||
              product.code.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      children: [
        const Text(
          'Transaksi Baru',
          style: TextStyle(
            color: _textColor,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Masukkan barang ke keranjang, lalu lanjutkan pembayaran.',
          style: TextStyle(color: _mutedColor, fontSize: 12),
        ),
        const SizedBox(height: 16),
        _TransactionPanel(
          title: 'Tambah Barang',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _barcodeController,
                onSubmitted: (_) => _addBarcode(),
                decoration: InputDecoration(
                  labelText: 'Scan barcode atau masukkan kode barang',
                  prefixIcon: const Icon(Icons.qr_code_scanner),
                  suffixIcon: IconButton(
                    tooltip: 'Tambah kode',
                    onPressed: _addBarcode,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, kategori, atau kode barang...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              for (final product in filteredProducts)
                _TransactionProductRow(
                  product: product,
                  onAdd: () {
                    widget.onAddToCart(product);
                    setState(() {});
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _TransactionPanel(
          title: 'Ringkasan Pembayaran',
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total Item',
                      style: TextStyle(color: _mutedColor, fontSize: 12),
                    ),
                  ),
                  Text(
                    '${widget.cart.fold<int>(0, (sum, line) => sum + line.quantity)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _AmountRow(label: 'Subtotal', amount: _subtotal),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Biaya Lain',
                      style: TextStyle(color: _mutedColor, fontSize: 12),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: _extraCostController,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.end,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.all(8),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6E9E7),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL AKHIR',
                      style: TextStyle(
                        color: _mutedColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatRupiah(_total),
                      style: const TextStyle(
                        color: _deepRed,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pelanggan',
                  style: TextStyle(
                    color: _mutedColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pelanggan umum',
                  style: TextStyle(color: _textColor, fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Metode Pembayaran',
                  style: TextStyle(
                    color: _mutedColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final method in ['Tunai', 'QRIS', 'Transfer', 'Tap NFC'])
                    ChoiceChip(
                      label: Text(method),
                      selected: _paymentMethod == method,
                      selectedColor: _brandRed,
                      labelStyle: TextStyle(
                        color: _paymentMethod == method
                            ? Colors.white
                            : _textColor,
                        fontSize: 11,
                      ),
                      onSelected: (_) {
                        setState(() => _paymentMethod = method);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _paidController,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Uang Dibayar',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              _AmountRow(
                label: 'Kembalian',
                amount: _paid > _total ? _paid - _total : 0,
                highlight: true,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fitur tahan transaksi belum tersedia',
                            ),
                          ),
                        );
                      },
                      child: const Text('Tahan'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onClearCart();
                        _paidController.clear();
                        setState(() {});
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _brandRed,
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _pay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF168653),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('BAYAR & CETAK'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TransactionPanel extends StatelessWidget {
  const _TransactionPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _textColor,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Divider(height: 18),
          child,
        ],
      ),
    );
  }
}

class _TransactionProductRow extends StatelessWidget {
  const _TransactionProductRow({required this.product, required this.onAdd});

  final _Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.shopping_bag_outlined, color: _deepRed),
      title: Text(
        product.name,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${product.category} - ${product.stock} stok',
        style: const TextStyle(fontSize: 10),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _formatRupiah(product.price),
            style: const TextStyle(
              color: _deepRed,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            tooltip: 'Tambah ke keranjang',
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle, color: _brandRed),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.highlight = false,
  });

  final String label;
  final int amount;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: highlight ? const Color(0xFF168653) : _mutedColor,
              fontSize: 12,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          _formatRupiah(amount),
          style: TextStyle(
            color: highlight ? const Color(0xFF168653) : _textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
