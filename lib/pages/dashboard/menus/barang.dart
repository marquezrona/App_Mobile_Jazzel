part of '../../dashboard.page.dart';

class _BarangPage extends StatefulWidget {
  const _BarangPage({
    required this.products,
    required this.onAdd,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final List<_Product> products;
  final VoidCallback onAdd;
  final ValueChanged<_Product> onView;
  final ValueChanged<_Product> onEdit;
  final ValueChanged<_Product> onDelete;

  @override
  State<_BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<_BarangPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = widget.products.where((product) {
      final query = _query.toLowerCase();
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.code.toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 20),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kelola Barang',
              style: TextStyle(
                color: _textColor,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Kelola informasi, harga, dan stok barang toko.',
              style: TextStyle(color: _mutedColor, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: widget.onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brandRed,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Barang'),
              ),
            ),
          ],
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Barang',
                      style: TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.products.length} barang',
                    style: const TextStyle(color: _mutedColor, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: 'Cari nama, kategori, atau kode barang...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'Barang tidak ditemukan.',
                      style: TextStyle(color: _mutedColor),
                    ),
                  ),
                )
              else
                ...filteredProducts.map(
                  (product) => _ProductManagementCard(
                    product: product,
                    onView: () => widget.onView(product),
                    onEdit: () => widget.onEdit(product),
                    onDelete: () => widget.onDelete(product),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductManagementCard extends StatelessWidget {
  const _ProductManagementCard({
    required this.product,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final _Product product;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCFB),
        border: Border.all(color: const Color(0xFFEDE4E0)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6E9E7),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.inventory_2_outlined, color: _deepRed),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: _textColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (product.description.isNotEmpty)
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: _mutedColor,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              _StockBadge(quantity: product.stock),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _ProductMeta(label: 'Kode', value: product.code),
              _ProductMeta(label: 'Kategori', value: product.category),
              _ProductMeta(label: 'Harga', value: _formatRupiah(product.price)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Lihat barang',
                onPressed: onView,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.visibility_outlined, size: 19),
              ),
              IconButton(
                tooltip: 'Ubah barang',
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                color: const Color(0xFFA56A00),
                icon: const Icon(Icons.edit_outlined, size: 19),
              ),
              IconButton(
                tooltip: 'Hapus barang',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                color: _brandRed,
                icon: const Icon(Icons.delete_outline, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductMeta extends StatelessWidget {
  const _ProductMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: const TextStyle(color: _mutedColor, fontSize: 10),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.quantity});

  final int quantity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: quantity < 10
            ? const Color(0xFFFFE6E3)
            : const Color(0xFFF4EAE8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$quantity stok',
        style: TextStyle(
          color: quantity < 10 ? _brandRed : _deepRed,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({this.product});

  final _Product? product;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _codeController;
  late final TextEditingController _categoryController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _codeController = TextEditingController(text: product?.code ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : '${product.price}',
    );
    _stockController = TextEditingController(
      text: product == null ? '' : '${product.stock}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Tambah Barang' : 'Ubah Barang'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(_nameController, 'Nama barang', required: true),
              _dialogField(_descriptionController, 'Deskripsi'),
              _dialogField(_codeController, 'Kode barang'),
              _dialogField(_categoryController, 'Kategori', required: true),
              _dialogField(
                _priceController,
                'Harga',
                required: true,
                numeric: true,
              ),
              _dialogField(
                _stockController,
                'Stok',
                required: true,
                numeric: true,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _Product(
                id:
                    widget.product?.id ??
                    DateTime.now().microsecondsSinceEpoch.toString(),
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim(),
                code: _codeController.text.trim().isEmpty
                    ? '-'
                    : _codeController.text.trim(),
                category: _categoryController.text.trim(),
                price: int.parse(_priceController.text.trim()),
                stock: int.parse(_stockController.text.trim()),
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: _brandRed),
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label wajib diisi';
          }
          if (numeric && int.tryParse(value ?? '') == null) {
            return '$label harus berupa angka';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
