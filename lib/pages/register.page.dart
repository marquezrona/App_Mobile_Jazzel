import 'package:flutter/material.dart';

import '../models/account.dart';
import '../services/account_store.dart';
import '../services/demo_database.dart';

const Color _brandRed = Color(0xFF9E1824);
const Color _darkRed = Color(0xFF74111B);
const Color _brandGold = Color(0xFFFFC629);
const Color _inputTint = Color(0xFFFFF4F2);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController tanggalLahirController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  DateTime? tanggalLahir;
  String? jenisKelamin;
  bool _obscurePassword = true;
  bool _isSaving = false;

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    tanggalLahirController.dispose();
    alamatController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _darkRed),
      suffixIcon: suffixIcon,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: _inputTint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE7D6D1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE7D6D1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: _brandRed, width: 1.5),
      ),
    );
  }

  Future<void> pilihTanggalLahir() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _brandRed,
              onPrimary: Colors.white,
              secondary: _brandGold,
            ),
          ),
          child: child!,
        );
      },
    );

    if (tanggal != null) {
      setState(() {
        tanggalLahir = tanggal;
        tanggalLahirController.text =
            '${tanggal.day}/${tanggal.month}/${tanggal.year}';
      });
    }
  }

  Future<void> _register() async {
    if (!formKey.currentState!.validate()) return;

    if (tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal lahir wajib dipilih')),
      );
      return;
    }

    if (!emailController.text.contains('@')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Format email tidak valid')));
      return;
    }

    if (passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final account = Account(
        name: namaController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        address: alamatController.text.trim(),
      );
      await AccountStore.register(account);
      if (mounted) Navigator.pop(context, account.name);
    } on DuplicateAccountException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Email sudah terdaftar')));
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Akun gagal disimpan: $error')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final registrationCard = Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: _darkRed,
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Kembali ke login'),
            ),
            const SizedBox(height: 18),
            const SizedBox(height: 4),
            TextFormField(
              controller: namaController,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama lengkap wajib diisi'
                  : null,
              decoration: _fieldDecoration(
                label: 'Nama Lengkap',
                icon: Icons.person_outline,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Email wajib diisi'
                  : null,
              decoration: _fieldDecoration(
                label: 'Email',
                icon: Icons.email_outlined,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: tanggalLahirController,
              readOnly: true,
              onTap: pilihTanggalLahir,
              decoration: _fieldDecoration(
                label: 'Tanggal Lahir',
                icon: Icons.calendar_month_outlined,
                suffixIcon: const Icon(Icons.date_range, color: _darkRed),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: jenisKelamin,
              validator: (value) =>
                  value == null ? 'Jenis kelamin wajib dipilih' : null,
              decoration: _fieldDecoration(
                label: 'Jenis Kelamin',
                icon: Icons.people_outline,
              ),
              items: const [
                DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
                DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
              ],
              onChanged: (value) {
                setState(() {
                  jenisKelamin = value;
                });
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: alamatController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 3,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Alamat wajib diisi'
                  : null,
              decoration: _fieldDecoration(
                label: 'Alamat',
                icon: Icons.location_on_outlined,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: _obscurePassword,
              validator: (value) => value == null || value.isEmpty
                  ? 'Password wajib diisi'
                  : null,
              decoration: _fieldDecoration(
                label: 'Password',
                icon: Icons.lock_outline,
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? 'Tampilkan password'
                      : 'Sembunyikan password',
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF68758A),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Minimal 6 karakter.',
              style: TextStyle(fontSize: 12, color: Color(0xFF737373)),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brandGold,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Daftar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: _brandRed,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Column(
                              children: [
                                Text(
                                  'Registrasi',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Silakan lengkapi data diri Anda',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            registrationCard,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 4, 12, 14),
              child: Text(
                'JAZEEL',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
