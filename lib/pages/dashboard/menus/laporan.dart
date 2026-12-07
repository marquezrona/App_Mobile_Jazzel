part of '../../dashboard.page.dart';

class _LaporanPage extends StatefulWidget {
  const _LaporanPage({required this.products, required this.transactions});

  final List<_Product> products;
  final List<DemoTransaction> transactions;

  @override
  State<_LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<_LaporanPage> {
  final DateTime _today = DateTime.now();
  late DateTime _selectedDate = _today;
  late DateTime _appliedDate = _today;
  String _grouping = 'Hari';
  String _appliedGrouping = 'Hari';

  String _dateLabel(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  int _salesBetween(DateTime start, DateTime end) => widget.transactions
      .where(
        (transaction) =>
            !transaction.createdAt.isBefore(start) &&
            transaction.createdAt.isBefore(end),
      )
      .fold<int>(0, (total, transaction) => total + transaction.total);

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: _today,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _brandRed,
            onPrimary: Colors.white,
            secondary: _gold,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _notifyExport(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ekspor $format belum tersedia di versi mobile')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayStart = DateTime(_today.year, _today.month, _today.day);
    final weekStart = _periodStart(_today, 'Minggu');
    final monthStart = DateTime(_today.year, _today.month);
    final appliedStart = _periodStart(_appliedDate, _appliedGrouping);
    final appliedEnd = _periodEnd(_appliedDate, _appliedGrouping);
    final periodTransactions =
        widget.transactions
            .where(
              (transaction) =>
                  !transaction.createdAt.isBefore(appliedStart) &&
                  transaction.createdAt.isBefore(appliedEnd),
            )
            .toList()
          ..sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );
    final periodSales = periodTransactions.fold<int>(
      0,
      (total, transaction) => total + transaction.total,
    );
    final todayTransactions = widget.transactions
        .where(
          (transaction) =>
              !transaction.createdAt.isBefore(todayStart) &&
              transaction.createdAt.isBefore(
                todayStart.add(const Duration(days: 1)),
              ),
        )
        .toList();
    final todaySales = _salesBetween(
      todayStart,
      todayStart.add(const Duration(days: 1)),
    );
    final weekSales = _salesBetween(
      weekStart,
      weekStart.add(const Duration(days: 7)),
    );
    final nextMonth = DateTime(_today.year, _today.month + 1);
    final monthSales = _salesBetween(monthStart, nextMonth);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RINGKASAN TOKO',
              style: TextStyle(
                color: _mutedColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Laporan Penjualan',
              style: TextStyle(
                color: _textColor,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ringkasan penjualan seluruh kasir dan transaksi berdasarkan periode.',
              style: TextStyle(color: _mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 9,
              crossAxisSpacing: 9,
              childAspectRatio: 1.65,
              children: [
                _ReportMetricCard(
                  title: 'PENJUALAN HARI INI',
                  value: _formatRupiah(todaySales),
                  icon: Icons.today_outlined,
                  color: _brandRed,
                ),
                _ReportMetricCard(
                  title: 'PENJUALAN MINGGU INI',
                  value: _formatRupiah(weekSales),
                  icon: Icons.date_range_outlined,
                  color: Color(0xFF8872B5),
                ),
                _ReportMetricCard(
                  title: 'PENJUALAN BULAN INI',
                  value: _formatRupiah(monthSales),
                  icon: Icons.calendar_month_outlined,
                  color: Color(0xFFE19A36),
                ),
                _ReportMetricCard(
                  title: 'TRANSAKSI ${_dateLabel(_today)}',
                  value: '${todayTransactions.length}',
                  icon: Icons.receipt_long_outlined,
                  color: const Color(0xFF309B78),
                ),
                _ReportMetricCard(
                  title: 'PRODUK AKTIF',
                  value:
                      '${widget.products.where((product) => product.stock > 0).length}',
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF547FB1),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ReportPanel(
              title: 'Pilih Pengelompokan Transaksi',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kelompokkan berdasarkan',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _grouping,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Hari', child: Text('Hari')),
                      DropdownMenuItem(value: 'Minggu', child: Text('Minggu')),
                      DropdownMenuItem(value: 'Bulan', child: Text('Bulan')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _grouping = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pilih tanggal transaksi',
                    style: TextStyle(
                      color: _textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _textColor,
                      minimumSize: const Size(double.infinity, 44),
                      alignment: Alignment.centerLeft,
                      side: const BorderSide(color: Color(0xFFE0D8D4)),
                    ),
                    icon: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text(_dateLabel(_selectedDate)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _appliedDate = _selectedDate;
                            _appliedGrouping = _grouping;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brandRed,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.filter_alt_outlined, size: 16),
                        label: const Text('Tampilkan'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _grouping = 'Hari';
                            _appliedGrouping = 'Hari';
                            _selectedDate = _today;
                            _appliedDate = _today;
                          });
                        },
                        child: const Text('Hari ini'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Menampilkan laporan berdasarkan $_appliedGrouping.',
                    style: const TextStyle(color: _mutedColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _ReportPanel(
              title:
                  'Transaksi $_appliedGrouping - ${_dateLabel(_appliedDate)}',
              trailing: Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    tooltip: 'Unduh PDF',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _notifyExport('PDF'),
                    icon: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: _brandRed,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Unduh Excel',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _notifyExport('Excel'),
                    icon: const Icon(
                      Icons.table_view_outlined,
                      color: Color(0xFF168653),
                    ),
                  ),
                  Center(
                    child: Text(
                      '${periodTransactions.length} transaksi',
                      style: const TextStyle(color: _mutedColor, fontSize: 10),
                    ),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Penjualan periode ini: ${_formatRupiah(periodSales)}',
                      style: const TextStyle(color: _mutedColor, fontSize: 12),
                    ),
                  ),
                  const Divider(height: 20),
                  if (periodTransactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 22),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            color: Color(0xFFB4AAA5),
                            size: 38,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada transaksi pada periode ini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _mutedColor, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final transaction in periodTransactions)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.receipt_long_outlined,
                          color: _deepRed,
                        ),
                        title: Text(
                          transaction.items
                              .map(
                                (item) =>
                                    '${item.productName} x${item.quantity}',
                              )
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
                          style: const TextStyle(
                            color: _mutedColor,
                            fontSize: 10,
                          ),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportMetricCard extends StatelessWidget {
  const _ReportMetricCard({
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
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _gold),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(icon, size: 17, color: color),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: _textColor,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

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
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const Divider(height: 18),
          child,
        ],
      ),
    );
  }
}
