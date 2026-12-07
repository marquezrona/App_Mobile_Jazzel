part of '../../dashboard.page.dart';

class _DashboardOverview extends StatelessWidget {
  const _DashboardOverview({
    required this.products,
    required this.transactions,
  });

  final List<_Product> products;
  final List<DemoTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final recentStock = products.reversed
        .take(4)
        .map(
          (product) => _StockItem(
            name: product.name,
            category: product.category,
            quantity: product.stock,
          ),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
          children: [
            Text(
              'Dashboard Admin',
              style: TextStyle(
                fontSize: constraints.maxWidth < 380 ? 23 : 26,
                fontWeight: FontWeight.w800,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ringkasan stok dan aktivitas Toko Jazzel',
              style: TextStyle(fontSize: 13, color: _mutedColor),
            ),
            const SizedBox(height: 16),
            _SummaryGrid(
              crossAxisCount: constraints.maxWidth >= 760 ? 4 : 2,
              products: products,
            ),
            const SizedBox(height: 14),
            _ActivityChartCard(transactions: transactions),
            const SizedBox(height: 14),
            _RecentSalesCard(
              transactions: transactions.reversed.take(4).toList(),
            ),
            const SizedBox(height: 14),
            _StockStatusCard(
              activeCount: products
                  .where((product) => product.stock > 0)
                  .length,
              totalCount: products.length,
            ),
            const SizedBox(height: 14),
            _RecentStockCard(items: recentStock),
          ],
        );
      },
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.crossAxisCount, required this.products});

  final int crossAxisCount;
  final List<_Product> products;

  @override
  Widget build(BuildContext context) {
    final inventoryValue = products.fold<int>(
      0,
      (total, product) => total + product.price * product.stock,
    );
    final lowStockCount = products
        .where((product) => product.stock < 10)
        .length;
    return GridView.count(
      crossAxisCount: crossAxisCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: crossAxisCount == 2 ? 1.7 : 2.05,
      children: [
        _SummaryCard(
          title: 'NILAI PERSEDIAAN',
          value: _formatRupiah(inventoryValue),
          icon: Icons.account_balance_wallet_outlined,
          color: Color(0xFFB63E43),
        ),
        _SummaryCard(
          title: 'TOTAL BARANG',
          value: '${products.length}',
          icon: Icons.inventory_2_outlined,
          color: Color(0xFF8872B5),
        ),
        _SummaryCard(
          title: 'BARANG AKTIF',
          value: '${products.where((product) => product.stock > 0).length}',
          icon: Icons.check_circle_outline,
          color: Color(0xFF309B78),
        ),
        _SummaryCard(
          title: 'STOK RENDAH',
          value: '$lowStockCount',
          icon: Icons.warning_amber_outlined,
          color: Color(0xFFE19A36),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: _textColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
        ],
      ),
    );
  }
}

class _ActivityChartCard extends StatelessWidget {
  const _ActivityChartCard({required this.transactions});

  final List<DemoTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day - 6 + index),
    );
    final sales = days.map((day) {
      return transactions
          .where(
            (transaction) =>
                transaction.createdAt.year == day.year &&
                transaction.createdAt.month == day.month &&
                transaction.createdAt.day == day.day,
          )
          .fold<int>(0, (total, transaction) => total + transaction.total);
    }).toList();
    final weeklyTotal = sales.fold<int>(0, (total, amount) => total + amount);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RINGKASAN',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Aktivitas Penjualan',
            style: TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '7 hari terakhir - ${_formatRupiah(weeklyTotal)}',
            style: TextStyle(color: _mutedColor, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(height: 150, child: _SalesChart(values: sales)),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((day) => _ChartDay(day)).toList(),
          ),
        ],
      ),
    );
  }
}

class _ChartDay extends StatelessWidget {
  const _ChartDay(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final label =
        '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
    return Text(label, style: const TextStyle(color: _mutedColor, fontSize: 9));
  }
}

class _SalesChart extends StatelessWidget {
  const _SalesChart({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SalesChartPainter(values),
      child: const SizedBox.expand(),
    );
  }
}

class _SalesChartPainter extends CustomPainter {
  const _SalesChartPainter(this.values);

  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const horizontalInset = 10.0;
    const verticalInset = 10.0;
    final chartHeight = size.height - verticalInset * 2;
    final chartWidth = size.width - horizontalInset * 2;
    final gridPaint = Paint()
      ..color = const Color(0xFFECE4DF)
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = verticalInset + chartHeight * i / 3;
      canvas.drawLine(
        Offset(horizontalInset, y),
        Offset(size.width - horizontalInset, y),
        gridPaint,
      );
    }

    final maxValue = values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final points = List<Offset>.generate(values.length, (index) {
      return Offset(
        horizontalInset +
            chartWidth * index / (values.length > 1 ? values.length - 1 : 1),
        verticalInset +
            chartHeight * (maxValue == 0 ? 1 : 1 - values[index] / maxValue),
      );
    });

    final fillPath = Path()
      ..moveTo(points.first.dx, size.height - verticalInset)
      ..lineTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      fillPath.lineTo(point.dx, point.dy);
    }
    fillPath
      ..lineTo(points.last.dx, size.height - verticalInset)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..color = _brandRed.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = _brandRed
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );

    for (final point in points) {
      canvas.drawCircle(point, 3.5, Paint()..color = _brandRed);
      canvas.drawCircle(point, 1.8, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _SalesChartPainter oldDelegate) => true;
}

class _RecentSalesCard extends StatelessWidget {
  const _RecentSalesCard({required this.transactions});

  final List<DemoTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AKTIVITAS',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Transaksi Terbaru',
            style: TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Belum ada aktivitas penjualan.',
                style: TextStyle(color: _mutedColor, fontSize: 12),
              ),
            )
          else
            for (final transaction in transactions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.receipt_long_outlined,
                  color: _deepRed,
                ),
                title: Text(
                  transaction.items
                      .map((item) => '${item.productName} x${item.quantity}')
                      .join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${_formatDateTime(transaction.createdAt)} · ${transaction.paymentMethod}',
                  style: const TextStyle(color: _mutedColor, fontSize: 10),
                ),
                trailing: Text(
                  _formatRupiah(transaction.total),
                  style: const TextStyle(
                    color: _deepRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _StockStatusCard extends StatelessWidget {
  const _StockStatusCard({required this.activeCount, required this.totalCount});

  final int activeCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final progress = totalCount == 0 ? 0.0 : activeCount / totalCount;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KATALOG',
                  style: TextStyle(
                    color: _mutedColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Status Barang',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '$activeCount barang aktif dari $totalCount barang',
                  style: TextStyle(color: _mutedColor, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor: const Color(0xFFEDE7E3),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF309B78),
                    ),
                  ),
                ),
                Text(
                  '$activeCount/$totalCount',
                  style: TextStyle(
                    color: _textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentStockCard extends StatelessWidget {
  const _RecentStockCard({required this.items});

  final List<_StockItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PERSEDIAAN',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Stok Barang Terbaru',
            style: TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFEDE7E3)),
          for (int i = 0; i < items.length; i++) ...[
            _StockRow(item: items[i]),
            if (i < items.length - 1)
              const Divider(height: 1, color: Color(0xFFEDE7E3)),
          ],
        ],
      ),
    );
  }
}

class _StockItem {
  const _StockItem({
    required this.name,
    required this.category,
    required this.quantity,
  });

  final String name;
  final String category;
  final int quantity;
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.item});

  final _StockItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          const Icon(Icons.inventory_2_outlined, color: _deepRed, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: _textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.category,
                  style: const TextStyle(color: _mutedColor, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF4EAE8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${item.quantity} stok',
              style: const TextStyle(
                color: _deepRed,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
