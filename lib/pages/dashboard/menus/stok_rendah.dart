part of '../../dashboard.page.dart';

class _LowStockPage extends StatelessWidget {
  const _LowStockPage({required this.products});

  final List<_Product> products;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      children: [
        const Text(
          'Stok Rendah',
          style: TextStyle(
            color: _textColor,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Barang dengan sisa stok kurang dari 10 perlu segera diperiksa atau ditambahkan.',
          style: TextStyle(color: _mutedColor, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _gold),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Barang Stok Rendah',
                      style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Text(
                    '${products.length} barang',
                    style: const TextStyle(color: _mutedColor, fontSize: 11),
                  ),
                ],
              ),
              const Divider(height: 20),
              if (products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        color: Color(0xFFB4AAA5),
                        size: 38,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tidak ada barang dengan stok di bawah 10.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _mutedColor, fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                ...products.map(
                  (product) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.warning_amber_outlined,
                      color: _brandRed,
                    ),
                    title: Text(product.name),
                    subtitle: Text(product.category),
                    trailing: _StockBadge(quantity: product.stock),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
